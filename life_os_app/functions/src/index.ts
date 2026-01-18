import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

admin.initializeApp();

const db = admin.firestore();
const messaging = admin.messaging();

// ============================================================================
// USER MANAGEMENT
// ============================================================================

/**
 * Creates a new user document when a user signs up
 */
export const onUserCreate = functions.auth.user().onCreate(async (user) => {
  const { uid, email, displayName, photoURL } = user;

  await db.collection('users').doc(uid).set({
    email,
    displayName: displayName || '',
    photoURL: photoURL || '',
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    onboardingCompleted: false,
    settings: {
      darkMode: true,
      notifications: true,
      haptics: true,
      weekStartsMonday: true,
      reminderTime: '09:00',
    },
    subscription: {
      tier: 'free',
      expiresAt: null,
    },
    stats: {
      totalHabits: 0,
      totalTasks: 0,
      totalWorkouts: 0,
      currentStreak: 0,
      longestStreak: 0,
    },
  });

  console.log(`Created user document for ${uid}`);
});

/**
 * Cleans up user data when a user is deleted
 */
export const onUserDelete = functions.auth.user().onDelete(async (user) => {
  const { uid } = user;
  const batch = db.batch();

  // Delete user document
  batch.delete(db.collection('users').doc(uid));

  // Delete habits
  const habits = await db.collection('habits').where('userId', '==', uid).get();
  habits.docs.forEach((doc) => batch.delete(doc.ref));

  // Delete tasks
  const tasks = await db.collection('tasks').where('userId', '==', uid).get();
  tasks.docs.forEach((doc) => batch.delete(doc.ref));

  // Delete workouts
  const workouts = await db.collection('workouts').where('userId', '==', uid).get();
  workouts.docs.forEach((doc) => batch.delete(doc.ref));

  // Delete journal entries
  const journals = await db.collection('journals').where('userId', '==', uid).get();
  journals.docs.forEach((doc) => batch.delete(doc.ref));

  await batch.commit();
  console.log(`Deleted all data for user ${uid}`);
});

// ============================================================================
// STREAK CALCULATIONS
// ============================================================================

/**
 * Updates habit streaks when a habit is logged
 */
export const onHabitLogCreate = functions.firestore
  .document('habits/{habitId}/logs/{logId}')
  .onCreate(async (snap, context) => {
    const { habitId } = context.params;
    const logData = snap.data();

    if (!logData.completed) return;

    const habitRef = db.collection('habits').doc(habitId);
    const habit = await habitRef.get();

    if (!habit.exists) return;

    const habitData = habit.data()!;
    const logs = await habitRef
      .collection('logs')
      .orderBy('date', 'desc')
      .limit(365)
      .get();

    // Calculate streak
    let currentStreak = 0;
    let lastDate: Date | null = null;

    for (const log of logs.docs) {
      const logDate = log.data().date.toDate();
      const completed = log.data().completed;

      if (!completed) break;

      if (lastDate === null) {
        currentStreak = 1;
      } else {
        const dayDiff = Math.floor(
          (lastDate.getTime() - logDate.getTime()) / (1000 * 60 * 60 * 24)
        );
        if (dayDiff === 1) {
          currentStreak++;
        } else {
          break;
        }
      }
      lastDate = logDate;
    }

    // Update habit with new streak
    const longestStreak = Math.max(currentStreak, habitData.longestStreak || 0);

    await habitRef.update({
      currentStreak,
      longestStreak,
      lastCompletedAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    // Update user stats
    const userId = habitData.userId;
    const userRef = db.collection('users').doc(userId);

    await userRef.update({
      'stats.currentStreak': currentStreak,
      'stats.longestStreak': admin.firestore.FieldValue.increment(
        currentStreak > (habitData.currentStreak || 0) ? 1 : 0
      ),
    });

    console.log(`Updated streak for habit ${habitId}: ${currentStreak} days`);
  });

// ============================================================================
// SCHEDULED FUNCTIONS
// ============================================================================

/**
 * Sends daily reminder notifications
 * Runs every day at 9:00 AM UTC
 */
export const sendDailyReminders = functions.pubsub
  .schedule('0 9 * * *')
  .timeZone('UTC')
  .onRun(async () => {
    const users = await db
      .collection('users')
      .where('settings.notifications', '==', true)
      .get();

    const messages: admin.messaging.Message[] = [];

    for (const user of users.docs) {
      const userData = user.data();
      const fcmToken = userData.fcmToken;

      if (!fcmToken) continue;

      // Get incomplete habits for today
      const habits = await db
        .collection('habits')
        .where('userId', '==', user.id)
        .where('isActive', '==', true)
        .get();

      if (habits.empty) continue;

      messages.push({
        token: fcmToken,
        notification: {
          title: '🌟 Time to build habits!',
          body: `You have ${habits.size} habits waiting. Let's make today count!`,
        },
        data: {
          type: 'daily_reminder',
          screen: '/habits',
        },
        android: {
          priority: 'high',
          notification: {
            channelId: 'daily_reminders',
            icon: 'ic_notification',
          },
        },
        apns: {
          payload: {
            aps: {
              badge: habits.size,
              sound: 'default',
            },
          },
        },
      });
    }

    if (messages.length > 0) {
      const response = await messaging.sendEach(messages);
      console.log(`Sent ${response.successCount} daily reminders`);
    }
  });

/**
 * Sends weekly summary every Sunday at 8 PM UTC
 */
export const sendWeeklySummary = functions.pubsub
  .schedule('0 20 * * 0')
  .timeZone('UTC')
  .onRun(async () => {
    const users = await db
      .collection('users')
      .where('settings.notifications', '==', true)
      .get();

    const oneWeekAgo = new Date();
    oneWeekAgo.setDate(oneWeekAgo.getDate() - 7);

    for (const user of users.docs) {
      const userData = user.data();
      const fcmToken = userData.fcmToken;

      if (!fcmToken) continue;

      // Calculate weekly stats
      const habits = await db
        .collection('habits')
        .where('userId', '==', user.id)
        .get();

      let totalCompleted = 0;
      let totalExpected = 0;

      for (const habit of habits.docs) {
        const logs = await habit.ref
          .collection('logs')
          .where('date', '>=', oneWeekAgo)
          .get();

        totalExpected += 7;
        totalCompleted += logs.docs.filter((l) => l.data().completed).length;
      }

      const completionRate = totalExpected > 0
        ? Math.round((totalCompleted / totalExpected) * 100)
        : 0;

      await messaging.send({
        token: fcmToken,
        notification: {
          title: '📊 Your Weekly Summary',
          body: `You completed ${completionRate}% of your habits this week. ${
            completionRate >= 80 ? 'Amazing work! 🎉' : 'Keep pushing! 💪'
          }`,
        },
        data: {
          type: 'weekly_summary',
          screen: '/analytics',
          completionRate: completionRate.toString(),
        },
      });
    }

    console.log('Sent weekly summaries');
  });

/**
 * Resets daily tasks every midnight UTC
 */
export const resetDailyTasks = functions.pubsub
  .schedule('0 0 * * *')
  .timeZone('UTC')
  .onRun(async () => {
    const tasks = await db
      .collection('tasks')
      .where('recurrence', '==', 'daily')
      .where('status', '==', 'done')
      .get();

    const batch = db.batch();

    tasks.docs.forEach((doc) => {
      batch.update(doc.ref, {
        status: 'now',
        completedAt: null,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    });

    await batch.commit();
    console.log(`Reset ${tasks.size} daily tasks`);
  });

// ============================================================================
// WEBHOOK HANDLERS
// ============================================================================

/**
 * Handles RevenueCat webhook events
 */
export const revenueCatWebhook = functions.https.onRequest(async (req, res) => {
  // Verify webhook signature (implement based on RevenueCat docs)
  const authHeader = req.headers.authorization;
  if (!authHeader || authHeader !== `Bearer ${process.env.REVENUECAT_WEBHOOK_SECRET}`) {
    res.status(401).send('Unauthorized');
    return;
  }

  const event = req.body;
  const { type, app_user_id: userId } = event;

  console.log(`RevenueCat webhook: ${type} for user ${userId}`);

  switch (type) {
    case 'INITIAL_PURCHASE':
    case 'RENEWAL':
      await db.collection('users').doc(userId).update({
        'subscription.tier': 'pro',
        'subscription.expiresAt': admin.firestore.Timestamp.fromDate(
          new Date(event.expiration_at_ms)
        ),
        'subscription.productId': event.product_id,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
      break;

    case 'CANCELLATION':
    case 'EXPIRATION':
      await db.collection('users').doc(userId).update({
        'subscription.tier': 'free',
        'subscription.expiresAt': null,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
      break;

    case 'BILLING_ISSUE':
      // Send notification about billing issue
      const user = await db.collection('users').doc(userId).get();
      const fcmToken = user.data()?.fcmToken;

      if (fcmToken) {
        await messaging.send({
          token: fcmToken,
          notification: {
            title: '⚠️ Billing Issue',
            body: 'Please update your payment method to continue your Pro subscription.',
          },
          data: {
            type: 'billing_issue',
            screen: '/settings',
          },
        });
      }
      break;
  }

  res.status(200).json({ received: true });
});

// ============================================================================
// ANALYTICS & INSIGHTS
// ============================================================================

/**
 * Calculates mood-habit correlations for a user
 */
export const calculateInsights = functions.firestore
  .document('moods/{moodId}')
  .onCreate(async (snap, context) => {
    const moodData = snap.data();
    const userId = moodData.userId;

    // Get recent mood and habit data
    const thirtyDaysAgo = new Date();
    thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);

    const moods = await db
      .collection('moods')
      .where('userId', '==', userId)
      .where('timestamp', '>=', thirtyDaysAgo)
      .orderBy('timestamp', 'desc')
      .get();

    if (moods.size < 7) return; // Need at least 7 days of data

    const habits = await db
      .collection('habits')
      .where('userId', '==', userId)
      .get();

    const correlations: Record<string, { habitName: string; correlation: number }> = {};

    for (const habit of habits.docs) {
      const habitData = habit.data();
      const logs = await habit.ref
        .collection('logs')
        .where('date', '>=', thirtyDaysAgo)
        .get();

      // Calculate correlation between habit completion and mood
      const dailyData: { completed: boolean; mood: number }[] = [];

      for (const mood of moods.docs) {
        const moodDate = mood.data().timestamp.toDate();
        const dayStart = new Date(moodDate.setHours(0, 0, 0, 0));
        const dayEnd = new Date(moodDate.setHours(23, 59, 59, 999));

        const dayLog = logs.docs.find((log) => {
          const logDate = log.data().date.toDate();
          return logDate >= dayStart && logDate <= dayEnd;
        });

        dailyData.push({
          completed: dayLog?.data().completed || false,
          mood: mood.data().mood,
        });
      }

      // Simple correlation calculation
      const completedMoods = dailyData.filter((d) => d.completed).map((d) => d.mood);
      const incompleteMoods = dailyData.filter((d) => !d.completed).map((d) => d.mood);

      if (completedMoods.length > 0 && incompleteMoods.length > 0) {
        const avgCompletedMood = completedMoods.reduce((a, b) => a + b, 0) / completedMoods.length;
        const avgIncompleteMood = incompleteMoods.reduce((a, b) => a + b, 0) / incompleteMoods.length;

        correlations[habit.id] = {
          habitName: habitData.name,
          correlation: avgCompletedMood - avgIncompleteMood,
        };
      }
    }

    // Store insights
    await db.collection('insights').doc(userId).set(
      {
        moodHabitCorrelations: correlations,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      { merge: true }
    );

    console.log(`Updated insights for user ${userId}`);
  });

// ============================================================================
// DATA EXPORT
// ============================================================================

/**
 * Exports all user data to JSON
 */
export const exportUserData = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'Must be logged in');
  }

  const userId = context.auth.uid;

  const [user, habits, tasks, journals, moods, workouts] = await Promise.all([
    db.collection('users').doc(userId).get(),
    db.collection('habits').where('userId', '==', userId).get(),
    db.collection('tasks').where('userId', '==', userId).get(),
    db.collection('journals').where('userId', '==', userId).get(),
    db.collection('moods').where('userId', '==', userId).get(),
    db.collection('workouts').where('userId', '==', userId).get(),
  ]);

  // Get habit logs
  const habitLogs: Record<string, any[]> = {};
  for (const habit of habits.docs) {
    const logs = await habit.ref.collection('logs').get();
    habitLogs[habit.id] = logs.docs.map((l) => l.data());
  }

  return {
    exportedAt: new Date().toISOString(),
    user: user.data(),
    habits: habits.docs.map((h) => ({
      ...h.data(),
      logs: habitLogs[h.id] || [],
    })),
    tasks: tasks.docs.map((t) => t.data()),
    journals: journals.docs.map((j) => j.data()),
    moods: moods.docs.map((m) => m.data()),
    workouts: workouts.docs.map((w) => w.data()),
  };
});
