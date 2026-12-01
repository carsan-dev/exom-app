// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get trainingDiscardPending => 'Discard this pending session';

  @override
  String trainingDiscardTitle(String day) {
    return 'Discard the session from $day?';
  }

  @override
  String trainingDiscardIdentity(String name, String date, String id) {
    return 'Training: $name\nDate: $date\nSession ID: $id';
  }

  @override
  String get trainingDiscardExplanation =>
      'This session has nothing waiting to be sent on this phone. It will be removed from the list.';

  @override
  String get trainingDiscardConfirm => 'Discard and delete';

  @override
  String get trainingDiscardSuccess => 'Session discarded.';

  @override
  String get trainingDiscardOwner =>
      'Cannot discard: the account or session has changed. Reopen the list with the corresponding account.';

  @override
  String get trainingDiscardIdentityChanged =>
      'Cannot discard: this session is no longer available or its identity has changed. Check the refreshed list.';

  @override
  String get trainingDiscardUnknownOwner =>
      'Cannot discard: ownership of the local data cannot be verified.';

  @override
  String get trainingDiscardConfirmed =>
      'Cannot discard: this session is already confirmed on the server.';

  @override
  String get trainingDiscardInFlight =>
      'Something from this session is being sent. Wait for it to finish and try again.';

  @override
  String get trainingDiscardDependencies =>
      'Cannot discard: there are marks from that day without a linked session, or evidence from another session. They are kept so no data is lost.';

  @override
  String get trainingDiscardConfirmEmpty => 'Discard';

  @override
  String get trainingDiscardLead =>
      'These will be deleted from this phone without being sent:';

  @override
  String get trainingDiscardWillDeleteMixed =>
      'Will be deleted from this phone:';

  @override
  String trainingDiscardExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
    );
    return '$_temp0';
  }

  @override
  String trainingDiscardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String trainingDiscardEvidence(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces of evidence',
      one: '1 piece of evidence',
    );
    return '$_temp0';
  }

  @override
  String trainingDiscardEvidenceVideo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count videos',
      one: '1 video',
    );
    return '$_temp0';
  }

  @override
  String trainingDiscardEvidencePhoto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return '$_temp0';
  }

  @override
  String get trainingDiscardCompletion =>
      'The session\'s pending completion (RPE and note)';

  @override
  String get trainingDiscardSentKept =>
      'Anything already sent stays in your history.';

  @override
  String trainingDiscardPossiblySent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count sends may have already reached the server; if they did, they stay in your history.',
      one:
          '1 send may have already reached the server; if it did, it stays in your history.',
    );
    return '$_temp0';
  }

  @override
  String get trainingDiscardIrreversible => 'This cannot be undone.';

  @override
  String get trainingDiscardChanged =>
      'The session changed while you were confirming. Review it and try again.';

  @override
  String get trainingDiscardFailure =>
      'Could not save the local discard. Data is retained. Check its status before trying again.';

  @override
  String get weeklyHunger => 'Weekly hunger (optional)';

  @override
  String get weeklyHungerScale =>
      '1 = no hunger · 10 = extreme hunger. Rate your week.';

  @override
  String get weeklyEnergy => 'Weekly energy (optional)';

  @override
  String get weeklyEnergyScale =>
      '1 = no energy · 10 = high energy. Rate your week.';

  @override
  String get weeklyDigestion => 'Weekly digestion (optional)';

  @override
  String get weeklyDigestionScale =>
      '1 = very poor, much discomfort · 10 = very good, no discomfort.';

  @override
  String get weeklyStressScale =>
      '0 = no stress · 5 = maximum stress. Original recap scale.';

  @override
  String get optionalRatingNoData => 'No data';

  @override
  String get appTagline => 'Your personal coach, always with you';

  @override
  String get loginHeadlineFirst => 'Your plan.';

  @override
  String get loginHeadlineSecond => 'Always with you.';

  @override
  String get loginSubtitle =>
      'Your coach creates your account when you start. Sign in with the email you gave them.';

  @override
  String get splashTagline => 'Train. Eat. Evolve.';

  @override
  String get splashWelcomeFirst => 'Let\'s go for';

  @override
  String get splashWelcomeSecond => 'your change.';

  @override
  String get splashSlowStart => 'Connecting…';

  @override
  String get emailFieldLabel => 'Email';

  @override
  String get emailValidationEmpty => 'Enter your email';

  @override
  String get emailValidationInvalid => 'Invalid email';

  @override
  String get passwordFieldLabel => 'Password';

  @override
  String get passwordShowTooltip => 'Show password';

  @override
  String get passwordHideTooltip => 'Hide password';

  @override
  String get passwordValidationEmpty => 'Enter your password';

  @override
  String get passwordValidationLength =>
      'Password must be at least 8 characters';

  @override
  String get forgotPasswordButton => 'Forgot your password?';

  @override
  String get emailFirstPrompt => 'Enter your email first';

  @override
  String get passwordResetEmailSent => 'Recovery email sent. Check your inbox.';

  @override
  String get passwordResetEmailFailed =>
      'Could not send the email. Check the address.';

  @override
  String get forgotPasswordTitle => 'Recover your password';

  @override
  String get forgotHeadlineFirst => 'Recover';

  @override
  String get forgotHeadlineSecond => 'your password.';

  @override
  String get forgotPasswordSubtitle =>
      'Enter the email associated with your account and we\'ll send you a link to reset it.';

  @override
  String get sendResetEmailButton => 'Send link';

  @override
  String get resetEmailSentTitle => 'Email sent';

  @override
  String get resetEmailSentFirst => 'Email';

  @override
  String get resetEmailSentSecond => 'sent.';

  @override
  String get resetEmailSentLinkTitle => 'Link sent';

  @override
  String resetEmailSentSubtitle(Object email) {
    return 'We\'ve sent a link to $email. Check your inbox and your junk mail folder.';
  }

  @override
  String get loginButton => 'Log in';

  @override
  String get continueWithDivider => 'or continue with';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get linkSocialTitle => 'Link sign-in';

  @override
  String linkSocialDescription(Object email, Object provider) {
    return 'An EXOM account already exists for $email. Enter your current password to link this sign-in.';
  }

  @override
  String get linkSocialConfirmButton => 'Link';

  @override
  String get accountLockedTitle => 'Account locked';

  @override
  String get accountLockedMessage =>
      'Your account has been temporarily locked.';

  @override
  String get accountLockedHeadlineFirst => 'Account';

  @override
  String get accountLockedHeadlineSecond => 'locked.';

  @override
  String get accountLockedCoachAuthor => 'Your coach';

  @override
  String get accountLockedCoachMessage => 'Contact me for more information.';

  @override
  String get backToLoginButton => 'Back to login';

  @override
  String get welcomeOnboarding => 'Welcome\nto EXOM!';

  @override
  String get onboardingStepsMessage => 'Follow these steps to get started.';

  @override
  String get completeProfileTitle => 'Complete your profile';

  @override
  String get completeProfileSubtitle =>
      'Add your details so your coach can personalize your plan.';

  @override
  String get waitForCoachTitle => 'Wait for your coach';

  @override
  String get waitForCoachSubtitle =>
      'We will assign you a personal coach who will design your routine.';

  @override
  String get startTransformationTitle => 'Start your transformation';

  @override
  String get startTransformationSubtitle =>
      'Follow your plan, track your progress, and reach your goals.';

  @override
  String get completeProfileButton => 'Complete profile';

  @override
  String get doItLaterButton => 'Do it later';

  @override
  String pageNotFoundError(String error) {
    return 'Page not found: $error';
  }

  @override
  String get userDefaultName => 'User';

  @override
  String get exomMemberLabel => 'EXOM Member';

  @override
  String get profileMenuItem => 'Profile';

  @override
  String get challengesMenuItem => 'Challenges';

  @override
  String get weeklyRecapMenuItem => 'Weekly recap';

  @override
  String get feedbackMenuItem => 'Feedback';

  @override
  String get settingsMenuItem => 'Settings';

  @override
  String get helpMenuItem => 'Help';

  @override
  String get logOutMenuItem => 'Log out';

  @override
  String get restDayTitle => 'Rest day';

  @override
  String get restDayMessage =>
      'You have no training assigned for today.\nTake the chance to recover.';

  @override
  String get openCalendarButton => 'Open calendar';

  @override
  String get todaysTrainingTitle => 'Today\'s training';

  @override
  String get todaysTrainingsTitle => 'Today\'s trainings';

  @override
  String assignedTrainingsCount(int count) {
    return '$count assigned trainings';
  }

  @override
  String get trainingUntitledLabel => 'Untitled';

  @override
  String get trainingCompletedLabel => 'Completed';

  @override
  String get viewTrainingButton => 'Open training';

  @override
  String get continueTrainingButton => 'Continue';

  @override
  String get startTrainingButton => 'Start';

  @override
  String get trainingStrength => 'Strength';

  @override
  String get trainingMobility => 'Mobility';

  @override
  String get todaysDietTitle => 'Today\'s diet';

  @override
  String get nutritionPlanDefault => 'Nutrition plan';

  @override
  String get nextMealLabel => 'Next';

  @override
  String get nextMealButton => 'Next meal';

  @override
  String get viewFullDietButton => 'Open full diet';

  @override
  String get todayLabel => 'Today';

  @override
  String get tomorrowLabel => 'Tomorrow';

  @override
  String get dayAfterTomorrowLabel => 'Day after tomorrow';

  @override
  String get yesterdayLabel => 'Yesterday';

  @override
  String get twoDaysAgoLabel => 'Two days ago';

  @override
  String inDaysLabel(int diff) {
    return 'In $diff days';
  }

  @override
  String daysAgoLabel(int diff) {
    return '$diff days ago';
  }

  @override
  String get keepItUpSubtitle => 'Keep it up!';

  @override
  String get sleepQualityGood => 'Good quality';

  @override
  String get sleepQualityFair => 'Fair quality';

  @override
  String get sleepQualityLow => 'Low sleep';

  @override
  String get allTrainingsSection => 'All trainings';

  @override
  String get noTrainingsAvailable => 'No trainings available';

  @override
  String get askCoachForPlan => 'Ask your coach to assign you a plan';

  @override
  String get noTrainingAssignedToday => 'No training assigned today';

  @override
  String get noTrainingAssignedForDate => 'No training assigned for that date';

  @override
  String get enjoyRestDay => 'Enjoy your rest day';

  @override
  String get noDietTodayMessage => 'You have no diet assigned today';

  @override
  String get noDietForDateMessage => 'You have no diet assigned for that date';

  @override
  String get contactCoachForPlanMessage =>
      'Ask your coach to assign you a nutrition plan';

  @override
  String get contactCoachButton => 'Contact coach';

  @override
  String get mealsOfTheDayLabel => 'Meals of the day';

  @override
  String dietMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meals',
      one: '$count meal',
    );
    return '$_temp0';
  }

  @override
  String get todaysPlanLabel => 'Today\'s plan';

  @override
  String get planForLabel => 'Plan for';

  @override
  String dietMealsProgress(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      completed,
      locale: localeName,
      other: 'completed',
      one: 'completed',
    );
    return '$completed/$total $_temp0';
  }

  @override
  String get completedFeminine => 'Completed';

  @override
  String get openPlan => 'Open plan';

  @override
  String get mealTypeBreakfast => 'Breakfast';

  @override
  String get mealTypeLunch => 'Lunch';

  @override
  String get mealTypeSnack => 'Snack';

  @override
  String get mealTypeDinner => 'Dinner';

  @override
  String get richInLabel => 'Rich in';

  @override
  String get openRecipeButton => 'Open recipe in Google';

  @override
  String get recipeButton => 'Recipe';

  @override
  String get mealCompletedButton => 'Completed';

  @override
  String get completeButton => 'Complete';

  @override
  String get markMealCompletedButton => 'Mark as completed';

  @override
  String mealMarkCompleteLabel(String meal) {
    return 'Mark $meal as completed';
  }

  @override
  String mealMarkUncompleteLabel(String meal) {
    return 'Unmark $meal as completed';
  }

  @override
  String get markExerciseCompletedButton => 'Mark as completed';

  @override
  String get exerciseCompletedButton => 'Exercise completed';

  @override
  String get nutritionalInfoTitle => 'Nutritional information';

  @override
  String get caloriesLabel => 'Calories';

  @override
  String get remainingToConsumeLabel => 'Remaining';

  @override
  String get remainingKcalLabel => 'kcal remaining';

  @override
  String remainingTrainingMinutes(int minutes) {
    return '≈ $minutes min remaining';
  }

  @override
  String remainingTrainingWork(int exercises, int sets) {
    return '$exercises exercises · $sets sets remaining';
  }

  @override
  String get proteinLabel => 'Protein';

  @override
  String get carbsLabel => 'Carbs';

  @override
  String get fatsLabel => 'Fats';

  @override
  String get ingredientsTitle => 'Ingredients';

  @override
  String get calendarLoadError => 'Could not load the calendar';

  @override
  String get trainingsCompletedThisWeek =>
      'training sessions completed this week';

  @override
  String get mealsCompletedThisWeek => 'meals completed this week';

  @override
  String get noActivityAssigned => 'No activity assigned';

  @override
  String get openDetail => 'Open detail';

  @override
  String get goToMonthButton => 'Go to month';

  @override
  String get warmUp => 'Warm-up';

  @override
  String get cooldown => 'Cooldown';

  @override
  String get addQuickNoteOptional => 'Add a quick note (optional)';

  @override
  String get yourTrainingNote => 'Your note';

  @override
  String get historicalDayNoteUnattributed =>
      'Historical day note · Execution attribution unavailable';

  @override
  String get trainerReply => 'Your trainer\'s reply';

  @override
  String get completedExercisesLabel => 'completed exercises';

  @override
  String get workoutCompletedMessage => 'Workout completed!';

  @override
  String get rest => 'rest';

  @override
  String get sets => 'Sets';

  @override
  String get repsOrTime => 'Reps/Time';

  @override
  String get restLabel => 'Rest';

  @override
  String exerciseMetadata(int sets, String reps, int rest) {
    String _temp0 = intl.Intl.pluralLogic(
      sets,
      locale: localeName,
      other: '$sets sets',
      one: '1 set',
    );
    return '$_temp0 x $reps · Rest ${rest}s';
  }

  @override
  String get description => 'Description';

  @override
  String get explanation => 'Explanation';

  @override
  String get technique => 'Technique';

  @override
  String get commonMistakes => 'Common mistakes';

  @override
  String get feedbackSentSuccessfully => 'Feedback sent successfully';

  @override
  String get noFeedbackYet => 'You have not sent any feedback yet';

  @override
  String get sendFeedback => 'Send feedback';

  @override
  String get fileUrlImageOrVideo => 'File URL (image or video)';

  @override
  String get urlIsRequired => 'URL is required';

  @override
  String get additionalNotesOptional => 'Additional notes (optional)';

  @override
  String get challengesTitle => 'My Challenges';

  @override
  String get challengesStreakHeadlineFirst => 'Days';

  @override
  String get challengesStreakHeadlineSecond => 'in a row.';

  @override
  String challengesStreakEarlierDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count earlier days',
      one: '+$count earlier day',
    );
    return '$_temp0';
  }

  @override
  String get challengesWeekHeadlineFirst => 'Your week.';

  @override
  String get challengesWeekHeadlineSecond => 'It counts too.';

  @override
  String get challengesLoadError => 'Could not load challenges';

  @override
  String get mainGoalSection => 'Main goal';

  @override
  String get weeklyChallengesSection => 'Weekly challenges';

  @override
  String get unlockedAchievementsSection => 'Unlocked achievements';

  @override
  String get viewAllButton => 'View all';

  @override
  String get achievementLocked => 'Locked';

  @override
  String get achievementBoardTitle => 'All achievements';

  @override
  String get noActiveChallenges => 'No active challenges';

  @override
  String get noActiveChallengesMessage =>
      'Your coach has not assigned any challenges yet. Start completing your workouts and meals to unlock automatic challenges.';

  @override
  String get lockedAchievementsHint => 'Complete challenges to unlock medals';

  @override
  String get noUnlockedAchievementsTitle => 'No achievements unlocked yet';

  @override
  String get noUnlockedAchievementsMessage =>
      'Complete challenges to unlock medals. You can view every available achievement.';

  @override
  String get pendingChallengeLabel => 'Pending challenge';

  @override
  String get challengeDeadlineLabel => 'Deadline';

  @override
  String get challengeUntilLabel => 'Until';

  @override
  String get helpCenter => 'Help center';

  @override
  String get helpCenterDescription =>
      'Everything important to use EXOM day to day: metrics, training, diet, offline mode, and contact options.';

  @override
  String get sendQuestionOrIssue => 'Send a question or issue';

  @override
  String get notificationsAndCache => 'Notifications and cache';

  @override
  String get supportAndLinks => 'Support and links';

  @override
  String get supportCenter => 'Support center';

  @override
  String get supportCenterDescription =>
      'Open EXOM\'s external support and contact page.';

  @override
  String get couldNotOpenSupportPage => 'Could not open the support page.';

  @override
  String get emailSupportDescription =>
      'Open your mail client with an email to soporte@exom.app.';

  @override
  String get couldNotOpenMailApp => 'Could not open the mail app.';

  @override
  String get frequentlyAskedQuestions => 'Frequently asked questions';

  @override
  String get helpHeadlineFirst => 'Your questions.';

  @override
  String get helpHeadlineSecond => 'With your coach.';

  @override
  String get helpCoachAuthor => 'Your coach';

  @override
  String get helpCoachText => 'If you can\'t find the answer, write to me.';

  @override
  String get helpOpensInBrowser => 'Opens in the browser';

  @override
  String get helpOpensInMail => 'Opens in your mail app';

  @override
  String get creditsDescription =>
      'EXOM product created as added value for clients. Main development by Carlos Sanchez Roman, with a Flutter mobile app and NestJS backend.';

  @override
  String get developer => 'Developer';

  @override
  String get couldNotOpenGithubProfile => 'Could not open the GitHub profile.';

  @override
  String get registerWeightMuscleAndMeasurements =>
      'How do I log my weight, muscle mass, and measurements?';

  @override
  String get registerWeightExplanation =>
      'Go to your profile and open \"My metrics\". There you can save weight, muscle mass, sleep hours, and body measurements. If you do not have a direct muscle-mass measurement, you can use the SEEN calculator with age, height, sex, and calf size to get an estimate.';

  @override
  String get markWorkoutCompleted => 'How do I mark a workout as completed?';

  @override
  String get markWorkoutExplanation =>
      'Open the day\'s workout from Home or from Trainings. You can mark exercises one by one or complete the entire session from the final summary.';

  @override
  String get markMealCompleted => 'How do I mark a meal as completed?';

  @override
  String get markMealExplanation =>
      'Open the day\'s diet, enter the corresponding meal, and tap the complete button. Home and Calendar will reflect the actual progress for the day.';

  @override
  String get useAppOffline => 'Can I use the app offline?';

  @override
  String get useAppOfflineExplanation =>
      'Yes. The app caches the latest loaded Home, Profile, Calendar, Diet, Training, and Metrics. Offline you can review that data, although changes will not be sent to the server.';

  @override
  String get weeklyRecapPurpose => 'What is the weekly recap for?';

  @override
  String get weeklyRecapExplanation =>
      'The recap lets you summarize your week so your coach understands how you performed, ate, rested, and how you felt.';

  @override
  String get contactCoachReportProblem =>
      'How do I contact my coach or report an issue?';

  @override
  String get contactCoachExplanation =>
      'Use the Feedback section to send questions, issues, or technical material. It is the main in-app channel for your coach or the support team to follow up with you.';

  @override
  String get profilePageTitle => 'Profile';

  @override
  String get profileFallbackUserName => 'EXOM USER';

  @override
  String get beginnerLevel => 'Beginner';

  @override
  String get intermediateLevel => 'Intermediate';

  @override
  String get advancedLevel => 'Advanced';

  @override
  String get loseWeightGoal => 'Lose weight';

  @override
  String get gainMuscleGoal => 'Gain muscle';

  @override
  String get maintainGoal => 'Maintain';

  @override
  String get improveFitnessGoal => 'Improve fitness';

  @override
  String get updateWeightButton => 'Update weight';

  @override
  String get updateMeasurementsButton => 'Update measurements';

  @override
  String get weeklyRecapButton => 'Weekly recap';

  @override
  String get weightProgressTitle => 'Weight progress';

  @override
  String get noDataYetMessage => 'No data yet';

  @override
  String get logMetricsPrompt =>
      'Log your weight and measurements to start\nseeing your progress.';

  @override
  String get logMetricsButton => 'Log metrics';

  @override
  String get muscleMassGoalTitle => 'Muscle mass goal';

  @override
  String get muscleMassLabel => 'Muscle mass';

  @override
  String get goalLabel => 'Goal';

  @override
  String get setYourGoal => 'Set your goal';

  @override
  String get latestMeasurementLabel => 'Latest measurement';

  @override
  String get updateYourMetrics => 'Update your metrics';

  @override
  String get currentCaption => 'current';

  @override
  String get muscleGoalEmptyState =>
      'Log a direct measurement or use the SEEN estimate from metrics to see your progress.';

  @override
  String get logOrCalculateButton => 'Log or calculate';

  @override
  String get ofGoalPercentage => 'of goal';

  @override
  String get daysWithinGoal => 'days within goal';

  @override
  String get todayCaption => 'today';

  @override
  String get bodyDataTitle => 'Body data';

  @override
  String get lastUpdatedLabel => 'Last updated';

  @override
  String get syncedWithProfileAndMetrics => 'Synced with profile and metrics';

  @override
  String get addHeightInMetrics => 'Add it in metrics to improve tracking';

  @override
  String get measurementsLabel => 'Measurements';

  @override
  String get noDataLabel => 'No data';

  @override
  String get updateMetricsButton => 'Update metrics';

  @override
  String get validHeightRequired => 'Enter a valid height before saving.';

  @override
  String get validWeightRequired => 'Enter a valid weight before saving.';

  @override
  String get validSleepRequired =>
      'Enter sleep hours in numeric format before saving.';

  @override
  String get validMuscleMassRequired =>
      'Enter a valid muscle mass before saving.';

  @override
  String measurementReviewTemplate(String measurement) {
    return 'Review the $measurement measurement before saving.';
  }

  @override
  String get noChangesMessage => 'You have not changed any metrics to save.';

  @override
  String get metricsPageTitle => 'Update metrics';

  @override
  String get metricsFormSubtitle =>
      'Weight, height, muscle mass, sleep and measurements';

  @override
  String metricsWeightDecrease(String step) {
    return 'Subtract $step';
  }

  @override
  String metricsWeightIncrease(String step) {
    return 'Add $step';
  }

  @override
  String get recordDateTitle => 'Record date';

  @override
  String get recordDateDescription =>
      'The record will be saved for the selected date, so you can log metrics and sleep from previous days.';

  @override
  String get heightSectionTitle => 'Height';

  @override
  String get heightDescription =>
      'Height is saved in your metrics history and also updates your profile to keep the SEEN calculation consistent.';

  @override
  String get weightSectionTitle => 'Weight';

  @override
  String get manualEntryToggle => 'Manual entry';

  @override
  String get metricsWeightTypeHint => 'Tap the number to type it.';

  @override
  String get weightUpdateNote =>
      'Weight is saved only if you change it in this update.';

  @override
  String get weightUpdateNoteToday =>
      'Today your profile weight is saved even if you don\'t change it.';

  @override
  String get muscleMassSectionTitle => 'Muscle mass';

  @override
  String get muscleMassDescription =>
      'Log your current estimate to compare your progress with your profile goal.';

  @override
  String get seenCalculatorTitle => 'SEEN calculator';

  @override
  String get seenCalculatorDescription =>
      'If you do not have a direct measurement, you can use an estimate based on age, height, sex, and calf circumference. Source: SEEN calculator, based on Santos et al., JPEN 2019.';

  @override
  String get seenSourceLink => 'Source: SEEN calculator and reference article';

  @override
  String get calculateEstimateButton => 'Calculate estimate';

  @override
  String get sleepHoursSectionTitle => 'Sleep hours';

  @override
  String get sleepHoursDescription =>
      'Enter how many hours you slept on the night corresponding to this date.';

  @override
  String get sleepVeryLow => 'Very low sleep';

  @override
  String get sleepInsufficient => 'Insufficient sleep';

  @override
  String get sleepOptimal => 'Optimal sleep';

  @override
  String get sleepTooMuch => 'Too much sleep';

  @override
  String get bodyMeasurementsTitle => 'Body measurements';

  @override
  String get listViewToggle => 'List';

  @override
  String get bodyViewToggle => 'Body';

  @override
  String get frontViewLabel => 'Front';

  @override
  String get backViewLabel => 'Back';

  @override
  String get saveMetricsButton => 'Save metrics';

  @override
  String get quickSeenEstimate => 'Quick SEEN estimate';

  @override
  String get seenFormulaDescription =>
      'Use the SEEN formula to estimate appendicular skeletal muscle mass from age, height, sex, and calf circumference. Source: Santos et al., JPEN 2019, referenced by SEEN.';

  @override
  String get ageLabel => 'Age';

  @override
  String get yearsLabel => 'years';

  @override
  String get calfLabel => 'Calf';

  @override
  String get sexLabel => 'Sex';

  @override
  String get maleOption => 'Male';

  @override
  String get femaleOption => 'Female';

  @override
  String get invalidAgeError => 'Enter a valid age.';

  @override
  String get invalidHeightError => 'Enter a valid height.';

  @override
  String get invalidCalfError => 'Enter a valid calf circumference.';

  @override
  String get selectSexError => 'Select a sex to apply the SEEN formula.';

  @override
  String get estimationFailedError =>
      'Could not calculate a valid estimate with those values.';

  @override
  String get calculateAndUseButton => 'Calculate and use';

  @override
  String get metricsSuccessMessage => 'Metrics saved successfully';

  @override
  String seenEstimateApplied(String estimate, String asmi) {
    return 'SEEN estimate applied: $estimate (ASMI $asmi kg/m²)';
  }

  @override
  String get recapStartTitle => 'Weekly ReCap Form';

  @override
  String get recapStartDescription =>
      'Complete the five steps so your coach understands how your week went and can adjust your plan.';

  @override
  String get recapStartButton => 'Start';

  @override
  String get recapSendFormButton => 'Send form';

  @override
  String get recapReviewAndSendButton => 'Review and send';

  @override
  String get recapImprovementTitle => 'Help us improve';

  @override
  String get recapImprovementRatingsTitle => 'Ratings';

  @override
  String get recapImprovementRatingsSubtitle =>
      'Your feedback helps us improve the experience and support.';

  @override
  String get recapWhatCanWeImprove => 'What can we improve?';

  @override
  String get recapTellUsMore => 'Tell us more';

  @override
  String get newRecap => 'New recap';

  @override
  String get editRecap => 'Edit recap';

  @override
  String get weeklyRecapTitle => 'Weekly recap';

  @override
  String get recapTraining => 'Training';

  @override
  String get recapNutrition => 'Nutrition';

  @override
  String get recapRecovery => 'Recovery';

  @override
  String get recapGeneral => 'General';

  @override
  String get couldNotLoadRecap => 'Could not load recap';

  @override
  String get weekWithoutDates => 'Week without dates';

  @override
  String get notRatedFeminine => 'Not rated';

  @override
  String get notRated => 'Not rated';

  @override
  String get noZonesSelected => 'No zones selected';

  @override
  String get noAreasSelected => 'No areas selected';

  @override
  String get youHaveNotSentAnyRecapYet => 'You have not sent any recap yet';

  @override
  String get useThisSpaceToSummarizeYourWeek =>
      'Use this space to summarize your week and give useful context to your coach.';

  @override
  String get createMyFirstRecap => 'Create my first recap';

  @override
  String get yourWeeklyHistory => 'Your weekly history';

  @override
  String get trackYourWeeksReviewPreviousRecaps =>
      'Track your weeks, review previous recaps, and continue pending drafts.';

  @override
  String get viewSummary => 'View summary';

  @override
  String get trainingNotRated => 'Training not rated';

  @override
  String get nutritionNotRated => 'Nutrition not rated';

  @override
  String get moodNotRated => 'Mood not rated';

  @override
  String get completeTheFourBlocksAndSendYourWeeklySummary =>
      'Complete the five steps and send your weekly summary.';

  @override
  String get sendRecap => 'Send recap';

  @override
  String get continueToNextStep => 'Continue to next step';

  @override
  String get generalState => 'General state';

  @override
  String get yourMentalAndEmotionalContextAlsoMatters =>
      'Your mental and emotional context also matters.';

  @override
  String get mainMood => 'Main mood';

  @override
  String get howYouFeltMostOfTheWeek => 'How you felt most of the week.';

  @override
  String get rateStressLevel => 'Rate stress level';

  @override
  String get enableItIfYouWantToReportThePressureOrLoadOfTheWeek =>
      'Enable it if you want to report the pressure or load of the week.';

  @override
  String get perceivedStress => 'Perceived stress';

  @override
  String get howMuchStressDidYouFeelThisWeek =>
      'How much stress did you feel this week?';

  @override
  String get serviceFeedback => 'Service feedback';

  @override
  String get helpImproveTheExperienceAndSupport =>
      'Help improve the experience and support.';

  @override
  String get rateTheApp => 'Rate the app';

  @override
  String get yourOverallExperienceWithTheApp =>
      'Your overall experience with the app.';

  @override
  String get rateTheService => 'Rate the service';

  @override
  String get howYouRateTheSupportReceivedThisWeek =>
      'How you rate the support received this week.';

  @override
  String get selectThePointsWhereYouWantMoreSupport =>
      'Select the points where you want more support.';

  @override
  String get finalComments => 'Final comments';

  @override
  String get closeTheWeekWithWhatMattersForYourCoach =>
      'Close the week with what matters most for your coach.';

  @override
  String get shareAnyRelevantDetailFromYourWeek =>
      'Share any relevant detail from your week.';

  @override
  String get suggestionsOrImprovements => 'Suggestions or improvements';

  @override
  String get egIWouldLikeMoreContextInTheSessions =>
      'Eg: I would like more context in the sessions or better guidance for the weekend.';

  @override
  String get loadAndFeelings => 'Load and feelings';

  @override
  String get tellUsHowYouFeltTrainingThisWeek =>
      'Tell us how you felt training this week.';

  @override
  String get overallEffort => 'Overall effort';

  @override
  String get howDidYouFeelWithTheTrainingLoad =>
      'How did you feel with the training load?';

  @override
  String get completedSessions => 'Completed sessions';

  @override
  String get howDoYouRateTheNumberOfSessions =>
      'How do you rate the number of sessions?';

  @override
  String get dailyActivity => 'Daily activity';

  @override
  String get dailyActivityRecapDescription =>
      'Add your everyday movement to complete the week\'s context.';

  @override
  String get averageDailySteps => 'Average daily steps';

  @override
  String get averageDailyStepsHelper =>
      'Check the average for the last seven days on your phone or watch.';

  @override
  String get averageDailyStepsHint => 'Eg: 8500';

  @override
  String get stepsPerDay => 'steps/day';

  @override
  String get averageDailyStepsRangeError =>
      'Enter a value between 0 and 200,000.';

  @override
  String get correctInvalidRecapFields =>
      'Correct invalid fields before saving or submitting.';

  @override
  String get perceivedProgress => 'Perceived progress';

  @override
  String get chooseTheProgressThatBestReflectsYourWeek =>
      'Choose the progress that best reflects your week.';

  @override
  String get progressPerception => 'Progress perception';

  @override
  String get yourOverallFeelingAboutThePlanProgress =>
      'Your overall feeling about the plan progress.';

  @override
  String get trainingNotes => 'Training notes';

  @override
  String get addContextSoYourCoachCanReviewYourWeekBetter =>
      'Add context so your coach can review your week better.';

  @override
  String get recapTrainingObservations => 'Observations';

  @override
  String get egItWasHardToKeepThePaceOnThursday =>
      'Eg: it was hard to keep the pace on Thursday or I noticed better squat technique.';

  @override
  String get weekQuality => 'Week quality';

  @override
  String get rateHowYourNutritionWentTheseDays =>
      'Rate how your nutrition went these days.';

  @override
  String get nutritionQuality => 'Nutrition quality';

  @override
  String get yourOverallPerceptionOfThisWeeksNutrition =>
      'Your overall perception of this week\'s nutrition.';

  @override
  String get mealQuality => 'Meal quality';

  @override
  String get howDoYouRateYourNutritionThisWeek =>
      'How do you rate your nutrition this week?';

  @override
  String get tellUsIfYouPaidAttentionToThisArea =>
      'Tell us if you paid attention to this area.';

  @override
  String get iWantToRateMyHydration => 'I want to rate my hydration';

  @override
  String get enableItIfYouWantToReportHowItWentDuringTheWeek =>
      'Enable it if you want to report how it went during the week.';

  @override
  String get hydrationLevel => 'Hydration level';

  @override
  String get chooseTheOptionThatFitsYouBest =>
      'Choose the option that fits you best.';

  @override
  String get nutritionNotes => 'Nutrition notes';

  @override
  String get addContextForIssuesCravingsOrDifficulties =>
      'Add context for issues, cravings, or difficulties.';

  @override
  String get egItWasHardToOrganizeBreakfasts =>
      'Eg: it was hard to organize breakfasts or I kept a better structure on weekends.';

  @override
  String get restAndRecovery => 'Rest and recovery';

  @override
  String get rateHowYourBodyRespondedThisWeek =>
      'Rate how your body responded this week.';

  @override
  String get selectTheRangeThatRepeatedTheMost =>
      'Select the range that repeated the most.';

  @override
  String get fatigueLevel => 'Fatigue level';

  @override
  String get howYourOverallEnergyFelt => 'How your overall energy felt.';

  @override
  String get discomfortOrTightness => 'Discomfort or tightness';

  @override
  String get tapTheAreasThatFeltTheMostLoaded =>
      'Tap the areas that felt the most loaded.';

  @override
  String get areasWithPainOrTension => 'Areas with pain or tension';

  @override
  String get tapTheAffectedBodyAreas => 'Tap the affected body areas.';

  @override
  String get painIntensity => 'Pain intensity';

  @override
  String get overallLevelOfDiscomfortFelt =>
      'Overall level of discomfort felt.';

  @override
  String get recoveryNotes => 'Recovery notes';

  @override
  String get addAnythingImportantToAdjustThePlan =>
      'Add anything important to adjust the plan.';

  @override
  String get egIStillHaveLowerBackTightness =>
      'Eg: I still have lower-back tightness or I have slept better since the training volume dropped.';

  @override
  String get appearanceSettingsTitle => 'Appearance';

  @override
  String get systemThemeOption => 'System';

  @override
  String get systemThemeDescription =>
      'Follow the mode configured on your device';

  @override
  String get lightThemeOption => 'Light';

  @override
  String get lightThemeDescription =>
      'Use the warm light palette aligned with the product look';

  @override
  String get darkThemeOption => 'Dark';

  @override
  String get darkThemeDescription =>
      'Keep the current night experience to reduce glare and fatigue';

  @override
  String get accountSettingsTitle => 'Account';

  @override
  String get editProfileOption => 'Edit profile';

  @override
  String get editProfileDescription =>
      'Photo, goal and visible personal details';

  @override
  String get myMetricsOption => 'My metrics';

  @override
  String get myMetricsDescription =>
      'Weight, muscle mass, sleep and body measurements';

  @override
  String get unitsSettingsTitle => 'Units';

  @override
  String get metricOption => 'Metric';

  @override
  String get metricDescription =>
      'Use kilograms and centimeters across the app';

  @override
  String get imperialDescription =>
      'Use pounds and inches while keeping metric storage internally';

  @override
  String get languageSettingsTitle => 'Language';

  @override
  String get systemLanguageOption => 'System';

  @override
  String get systemLanguageDescription =>
      'Automatically use the language configured on your device';

  @override
  String get spanishLanguageDescription => 'Main interface in Spanish.';

  @override
  String get englishLanguageDescription => 'Main interface in English.';

  @override
  String get privacySettingsTitle => 'Privacy';

  @override
  String get privacyPolicyOption => 'Privacy policy';

  @override
  String get privacyPolicyDescription =>
      'Open the external privacy policy to review data handling';

  @override
  String get supportContactOption => 'Support and contact';

  @override
  String get supportContactDescription => 'Open the EXOM support page.';

  @override
  String get emailSupportOption => 'Email support';

  @override
  String get emailSupportOptionDescription =>
      'Prepare an external email for support.';

  @override
  String get serviceSupportEmailOption => 'Service questions';

  @override
  String get serviceSupportEmailDescription =>
      'Email exom.method@gmail.com for account access, service and EXOM Method questions.';

  @override
  String get technicalSupportEmailOption => 'Technical questions';

  @override
  String get technicalSupportEmailDescription =>
      'Email csroman.dev@gmail.com for app errors, installation or technical issues.';

  @override
  String get notificationsSettingsTitle => 'Notifications';

  @override
  String get pushNotificationsOption => 'Push notifications';

  @override
  String get pushNotificationsDescription =>
      'Coach alerts, follow-up and reminders';

  @override
  String get restTimerSoundOption => 'Rest timer sound';

  @override
  String get restTimerSoundDescription =>
      'Play a sound when the rest timer finishes';

  @override
  String get dataAndSupportTitle => 'Data and support';

  @override
  String get offlineModeOption => 'Offline mode';

  @override
  String get offlineModeDescription =>
      'The app keeps the latest Home, Profile, Calendar, Diet and Training data loaded';

  @override
  String get clearCacheOption => 'Clear local cache';

  @override
  String get clearCacheDescription =>
      'Remove offline data stored on this device';

  @override
  String get sendFeedbackOption => 'Send feedback';

  @override
  String get sendFeedbackDescription =>
      'Share doubts, issues or technical feedback';

  @override
  String get helpAndFaqOption => 'Help and FAQ';

  @override
  String get helpAndFaqDescription =>
      'Frequently asked questions, offline usage and support';

  @override
  String get applicationSettingsTitle => 'Application';

  @override
  String get versionOption => 'Version';

  @override
  String get versionDescription => 'Current mobile client build';

  @override
  String get recommendedUpdateTitle => 'New version available';

  @override
  String get recommendedUpdateMessage =>
      'A recommended EXOM update is available. You can keep using the app, but we recommend installing the latest version.';

  @override
  String get requiredUpdateTitle => 'Update required';

  @override
  String get requiredUpdateMessage =>
      'Your EXOM version is no longer supported. Update the app to continue.';

  @override
  String get creditsOption => 'Credits';

  @override
  String get creditsOptionDescription => 'Product technology and stack';

  @override
  String get logOutButton => 'Log out';

  @override
  String get settingsPageTitle => 'Settings';

  @override
  String get updateStoreNotOpenedError => 'Could not open the app store.';

  @override
  String get updateStoreRetryHint => 'Tap «Update» to try again.';

  @override
  String get privacyPolicyNotOpenedError =>
      'Could not open the privacy policy.';

  @override
  String get supportPageNotOpenedError => 'Could not open the support page.';

  @override
  String get mailAppNotOpenedError => 'Could not open the mail app.';

  @override
  String themeAppliedNotification(String themeLabel) {
    return '$themeLabel theme applied';
  }

  @override
  String unitsAppliedNotification(String unitLabel) {
    return '$unitLabel units applied';
  }

  @override
  String languageAppliedNotification(String languageLabel) {
    return '$languageLabel language applied';
  }

  @override
  String get notificationsEnabledMessage =>
      'Notifications enabled on this device';

  @override
  String get notificationsDisabledMessage =>
      'Notifications disabled on this device';

  @override
  String get cacheDeletedMessage => 'Offline cache cleared successfully';

  @override
  String get settingsSubtitle => 'Theme, language, alerts and account';

  @override
  String get settingsThemeLabel => 'Theme';

  @override
  String get settingsUnitsHint =>
      'Metric uses kilograms and centimetres. Imperial uses pounds and inches.';

  @override
  String get clearCacheSheetBody =>
      'The data saved on this phone to use EXOM offline will be deleted. It will download again when you\'re online.';

  @override
  String get settingsPushEnableFailed =>
      'Push notifications couldn\'t be turned on. Still off.';

  @override
  String get settingsPushDisableFailed =>
      'Push notifications couldn\'t be turned off. Still on.';

  @override
  String get settingsSwitchEnableFailed => 'Couldn\'t turn it on. Still off.';

  @override
  String get settingsSwitchDisableFailed => 'Couldn\'t turn it off. Still on.';

  @override
  String deleteAccountConfirmHelper(String word) {
    return 'The button turns on when you type $word.';
  }

  @override
  String get clearCacheActiveWorkTitle => 'Clear local cache?';

  @override
  String get clearCacheActiveWorkMessage =>
      'You have an unfinished circuit on this device. Clearing the cache will discard its progress and you will not be able to resume it.';

  @override
  String get clearCacheConfirmButton => 'Clear cache';

  @override
  String get logoutUnfinishedWorkoutTitle => 'You have an unfinished workout';

  @override
  String get logoutUnfinishedWorkoutBody =>
      'It stays on this device and you\'ll see it when you sign back in with this account.';

  @override
  String get logoutUnfinishedWorkoutConfirm => 'Sign out';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get previous => 'Previous';

  @override
  String get continueButton => 'Continue';

  @override
  String get update => 'Update';

  @override
  String get created => 'Created';

  @override
  String get help => 'Help';

  @override
  String get feedback => 'Feedback';

  @override
  String get settings => 'Settings';

  @override
  String get history => 'History';

  @override
  String get image => 'Image';

  @override
  String get video => 'Video';

  @override
  String get reviewed => 'Reviewed';

  @override
  String get pending => 'Pending';

  @override
  String get today => 'Today';

  @override
  String get weight => 'Weight';

  @override
  String get height => 'Height';

  @override
  String get streak => 'Streak';

  @override
  String get days => 'days';

  @override
  String get hours => 'hours';

  @override
  String get years => 'years';

  @override
  String get sleep => 'Sleep';

  @override
  String get progress => 'Progress';

  @override
  String get notes => 'Notes';

  @override
  String get meals => 'Meals';

  @override
  String get training => 'Training';

  @override
  String get exercises => 'Exercises';

  @override
  String get nutrition => 'Nutrition';

  @override
  String get recovery => 'Recovery';

  @override
  String get general => 'General';

  @override
  String get quality => 'Quality';

  @override
  String get hydration => 'Hydration';

  @override
  String get mood => 'Mood';

  @override
  String get stress => 'Stress';

  @override
  String get effort => 'Effort';

  @override
  String get sessions => 'Sessions';

  @override
  String get completed => 'Completed';

  @override
  String get achievements => 'Achievements';

  @override
  String get challenges => 'Challenges';

  @override
  String get profile => 'Profile';

  @override
  String get calendar => 'Calendar';

  @override
  String get diets => 'Diets';

  @override
  String get restTimerTitle => 'Rest';

  @override
  String restTimerNextExercise(String name) {
    return 'Next: $name';
  }

  @override
  String get restTimerSkip => 'Skip';

  @override
  String get completeSetButton => 'Complete set';

  @override
  String get exerciseCompleted => 'Exercise completed!';

  @override
  String exerciseSetProgress(int current, int total) {
    return 'Set $current / $total';
  }

  @override
  String get startCircuitButton => 'Start circuit';

  @override
  String get completeCircuitButton => 'Circuit complete';

  @override
  String get markCircuitPendingButton => 'Mark circuit pending';

  @override
  String get circuitRoundRestTitle => 'Round rest';

  @override
  String circuitRoundProgress(int current, int total) {
    return 'Round $current / $total';
  }

  @override
  String circuitExerciseProgress(int current, int total) {
    return 'Exercise $current / $total';
  }

  @override
  String exerciseSeriesProgress(int completed, int total) {
    return '$completed/$total sets';
  }

  @override
  String get activeExerciseExecuting => 'Executing';

  @override
  String get activeExerciseResting => 'Resting';

  @override
  String activeExerciseLastWeight(String weight) {
    return 'Last weight: $weight kg';
  }

  @override
  String get activeExerciseCloseTitle => 'Leave exercise';

  @override
  String activeExerciseCloseMessage(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total sets',
      one: '1 set',
    );
    return 'You have completed $completed of $_temp0. You can resume later.';
  }

  @override
  String get activeExerciseDiscardTitle => 'Discard previous progress';

  @override
  String get activeExerciseDiscardMessage =>
      'There is saved progress from another workout. If you continue, that local progress will be discarded.';

  @override
  String get activeExerciseDiscardAction => 'Discard and continue';

  @override
  String get activeExerciseNoVideo => 'Video unavailable';

  @override
  String get startExerciseButton => 'Start exercise';

  @override
  String get resumeExerciseButton => 'Resume exercise';

  @override
  String get markExercisePendingButton => 'Mark as pending';

  @override
  String setPerformanceTitle(int setNumber) {
    return 'Set $setNumber';
  }

  @override
  String setPerformancePrescription(String prescription) {
    return 'Target: $prescription';
  }

  @override
  String setPerformancePrevious(String performance) {
    return 'Previous: $performance';
  }

  @override
  String get setPerformanceReps => 'Completed repetitions';

  @override
  String get setPerformanceSeconds => 'Completed seconds';

  @override
  String get setPerformanceWeightOptional => 'Weight used (optional)';

  @override
  String get setPerformanceRirOptional => 'Achieved RIR (optional)';

  @override
  String get setPerformanceRepsError => 'Enter at least 1 repetition';

  @override
  String get setPerformanceSecondsError => 'Enter at least 1 second';

  @override
  String get setPerformanceWeightError => 'Weight cannot be negative';

  @override
  String get setPerformanceRirError =>
      'RIR must be an integer between 0 and 10';

  @override
  String get setPerformanceDataError => 'Enter repetitions, seconds or weight';

  @override
  String get completeWithoutTracking => 'Complete without tracking';

  @override
  String get completeTrainingConfirmTitle => 'Complete the whole workout?';

  @override
  String get completeTrainingConfirmMessage =>
      'All pending exercises will be marked as completed. Required tracking and evidence will still be enforced.';

  @override
  String get completeTrainingRpeLabel => 'RPE (required, 1–10)';

  @override
  String get completeTrainingRpeExplanation =>
      'RPE measures how hard the workout felt to you: 1 is very easy, 10 is your maximum effort.';

  @override
  String get completeTrainingConfirmAction => 'Complete all';

  @override
  String get completeTrainingTrackingRequired =>
      'Record the required performance for every set before completing all.';

  @override
  String get completeTrainingSheetTitle => 'Finish session';

  @override
  String get completeTrainingSheetAction => 'Finish session';

  @override
  String get completeTrainingRpeQuestion => 'How hard was it? (RPE)';

  @override
  String get circuitExerciseRestTitle => 'Rest between exercises';

  @override
  String get feedbackQueued =>
      'Feedback queued. You can keep navigating while it uploads.';

  @override
  String get feedbackUploadFailed => 'Feedback upload failed.';

  @override
  String get weightInputTitle => 'Weight used?';

  @override
  String get weightInputHint => 'e.g. 20 (optional)';

  @override
  String get weightInputSkip => 'Skip';

  @override
  String get weightInputSave => 'Save';

  @override
  String weightBadgeLabel(String weight) {
    return '$weight kg';
  }

  @override
  String get feedbackSelectImage => 'Image';

  @override
  String get feedbackSelectVideo => 'Video';

  @override
  String get feedbackFromCamera => 'From camera';

  @override
  String get feedbackFromGallery => 'From gallery';

  @override
  String get feedbackUploading => 'Uploading...';

  @override
  String get feedbackSendFromExercise => 'Send feedback';

  @override
  String feedbackChosenFileA11y(String kind, String duration) {
    return '$kind, $duration';
  }

  @override
  String get circuitFeedbackAction => 'Send videos';

  @override
  String get circuitFeedbackTitle => 'Circuit videos';

  @override
  String get circuitFeedbackDescription =>
      'Add a video and an optional note to each exercise you want reviewed.';

  @override
  String circuitFeedbackSendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Send $count videos',
      one: 'Send 1 video',
    );
    return '$_temp0';
  }

  @override
  String get errorNetwork => 'Network error';

  @override
  String get errorAccountLocked => 'Account locked — contact your coach';

  @override
  String get errorSessionExpired => 'Session expired. Please log in again';

  @override
  String get errorForbidden => 'You don\'t have permission for this action';

  @override
  String get errorNotFound => 'Resource not found';

  @override
  String get errorServer => 'Server error. Try again later';

  @override
  String get retryButton => 'Retry';

  @override
  String get contactSupportButton => 'Contact support';

  @override
  String get viewOfflineButton => 'View offline';

  @override
  String get goToCalendarButton => 'Go to calendar';

  @override
  String get goHomeButton => 'Home';

  @override
  String get serverErrorTitle => 'Something went wrong';

  @override
  String get serverErrorMessage => 'The server couldn\'t process your request';

  @override
  String serverErrorMessageWithCode(String code) {
    return 'Error $code. The server couldn\'t process your request';
  }

  @override
  String get noConnectionTitle => 'No internet connection';

  @override
  String get noConnectionMessage => 'Check your connection and try again';

  @override
  String get notFoundTitle => 'Content not available';

  @override
  String get notFoundMessage =>
      'We couldn\'t find what you\'re looking for. It may have been removed or isn\'t available yet';

  @override
  String get selectedDateLabel => 'the selected date';

  @override
  String get measureNeck => 'Neck';

  @override
  String get measureShoulders => 'Shoulders';

  @override
  String get measureChest => 'Chest';

  @override
  String get measureArm => 'Arm';

  @override
  String get measureForearm => 'Forearm';

  @override
  String get leftSideLabel => 'Left';

  @override
  String get rightSideLabel => 'Right';

  @override
  String get leftSideShortLabel => 'Left';

  @override
  String get rightSideShortLabel => 'Right';

  @override
  String get measureWaist => 'Waist';

  @override
  String get measureHips => 'Hips';

  @override
  String get measureThigh => 'Thigh';

  @override
  String get measureCalf => 'Calf';

  @override
  String get metricsMeasureSheetKicker => '06 · Measurements';

  @override
  String metricsMeasureLast(String value, String date) {
    return 'Last: $value · $date';
  }

  @override
  String get metricsMeasureEdited => 'Edited';

  @override
  String get metricsMeasureTapZone => 'Tap an area to measure it';

  @override
  String get metricsMeasureDone => 'Done';

  @override
  String get metricsMeasureLeftInitial => 'L';

  @override
  String get metricsMeasureRightInitial => 'R';

  @override
  String metricsMeasureZoneLeft(String zone) {
    return '$zone, left side';
  }

  @override
  String metricsMeasureZoneRight(String zone) {
    return '$zone, right side';
  }

  @override
  String get noTrainingsAssigned => 'No trainings assigned';

  @override
  String get noTrainingsAssignedSubtitle =>
      'Your coach hasn\'t assigned a plan yet';

  @override
  String get noActivitiesThisMonth => 'No activities this month';

  @override
  String get noActivitiesThisMonthSubtitle => 'No trainings or diets scheduled';

  @override
  String get noPastTrainingsThisMonth => 'No past workouts this month';

  @override
  String get noPastTrainingsThisMonthSubtitle =>
      'Workouts from past days will show up here.';

  @override
  String get onboardingWelcomeTitle => 'Welcome to EXOM!';

  @override
  String get onboardingWelcomeDescription =>
      'Set up your profile in a few steps so your coach can personalize your plan.';

  @override
  String get onboardingStartButton => 'Get started';

  @override
  String get onboardingDoItLaterButton => 'Do it later';

  @override
  String get onboardingBasicsTitle => 'Basic info';

  @override
  String get onboardingFirstNameLabel => 'First name';

  @override
  String get onboardingLastNameLabel => 'Last name';

  @override
  String get onboardingBirthDateLabel => 'Date of birth';

  @override
  String get onboardingAvatarLabel => 'Profile photo (optional)';

  @override
  String get onboardingBodyTitle => 'Your body';

  @override
  String get onboardingHeightLabel => 'Height (cm)';

  @override
  String get onboardingWeightLabel => 'Weight (kg)';

  @override
  String get onboardingGoalsTitle => 'Your goals';

  @override
  String get onboardingLevelLabel => 'Level';

  @override
  String get onboardingMainGoalLabel => 'Main goal';

  @override
  String get onboardingMuscleMassGoalLabel => 'Muscle mass goal (kg, optional)';

  @override
  String get onboardingTargetCaloriesLabel => 'Target calories (optional)';

  @override
  String get onboardingFirstNameRequired => 'Enter your first name';

  @override
  String get onboardingLastNameRequired => 'Enter your last name';

  @override
  String get onboardingCompleteProfileButton => 'Complete profile';

  @override
  String get onboardingSummaryTitle => 'Summary';

  @override
  String get onboardingConfirmButton => 'Confirm';

  @override
  String get onboardingEditButton => 'Edit';

  @override
  String onboardingProgressComplete(int percent) {
    return 'Profile $percent% complete';
  }

  @override
  String get onboardingProfileIncomplete => 'Profile incomplete';

  @override
  String get onboardingProfileHalfDone => 'Profile half done';

  @override
  String get onboardingProfileAlmostComplete => 'Profile almost complete';

  @override
  String get onboardingProfileComplete => 'Profile complete';

  @override
  String onboardingProfileCompletionA11y(String label, int percent) {
    return '$label, $percent%';
  }

  @override
  String get onboardingSkipButton => 'Skip';

  @override
  String get onboardingNextButton => 'Next';

  @override
  String get onboardingSubmittingMessage => 'Saving your profile...';

  @override
  String get onboardingSuccessMessage => 'Profile complete!';

  @override
  String get onboardingErrorMessage =>
      'Error saving profile. Please try again.';

  @override
  String get onboardingWelcomeKicker => 'Welcome to EXOM';

  @override
  String get onboardingWelcomeHeadlineFirst => 'Your change.';

  @override
  String get onboardingWelcomeHeadlineSecond => 'With my method.';

  @override
  String get onboardingMethodOneTitle => 'I start from your reality.';

  @override
  String get onboardingMethodOneBody =>
      'First of all, your starting point: tell me about yourself and how you live.';

  @override
  String get onboardingMethodTwoTitle => 'You know what to do.';

  @override
  String get onboardingMethodTwoBody =>
      'With your plan in the app, every day you know what\'s next: your training, your nutrition and your progress.';

  @override
  String get onboardingMethodThreeTitle => 'I adjust it with you.';

  @override
  String get onboardingMethodThreeBody =>
      'I review how you\'re doing and adjust the plan with you, based on your progress.';

  @override
  String get onboardingWelcomeSteps =>
      'Let\'s set up your profile in four steps. It takes a minute and you can change it whenever you like.';

  @override
  String get onboardingBasicsHeadlineFirst => 'Basic details.';

  @override
  String get onboardingBasicsHeadlineSecond => 'I start from your reality.';

  @override
  String get onboardingBodyHeadlineFirst => 'Your body.';

  @override
  String get onboardingBodyHeadlineSecond => 'Your starting point.';

  @override
  String get onboardingGoalsHeadlineFirst => 'Your goals.';

  @override
  String get onboardingGoalsHeadlineSecond => 'With me by your side.';

  @override
  String get onboardingSummaryHeadlineFirst => 'Summary.';

  @override
  String get onboardingSummaryHeadlineSecond => 'Let\'s go for your change.';

  @override
  String get onboardingTargetsLabel => 'Targets';

  @override
  String get onboardingNumeralHint =>
      'Tap the figure to type it. Decimals use a point.';

  @override
  String onboardingStepDecrease(String step) {
    return 'Subtract $step';
  }

  @override
  String onboardingStepIncrease(String step) {
    return 'Add $step';
  }

  @override
  String get onboardingNumberInvalid => 'Enter a valid number.';

  @override
  String get onboardingNumberNotPositive => 'Enter a value greater than 0.';

  @override
  String get onboardingPreviousStep => 'Previous step';

  @override
  String get onboardingSaveErrorTitle => 'Error saving profile.';

  @override
  String get onboardingSaveErrorBody =>
      'Try again; your details are still here.';

  @override
  String get continueDraftRecap => 'Continue draft';

  @override
  String get recapAlreadySubmittedThisWeek =>
      'You already have a recap submitted this week';

  @override
  String get tutorialPromptTitle => 'Want a quick tour?';

  @override
  String get tutorialPromptDescription =>
      'We\'ll show you around the main sections of the app in just a few seconds.';

  @override
  String get tutorialStartButton => 'Start guide';

  @override
  String get tutorialSkipButton => 'Skip';

  @override
  String get promptDontShowAgain => 'Don\'t show again';

  @override
  String get recapSundayPromptTitle => 'It\'s recap day';

  @override
  String get recapSundayPromptBody =>
      'Tell me how your week went. It takes five steps.';

  @override
  String get recapSundayPromptFill => 'Fill in recap';

  @override
  String get tutorialHomeTitle => 'Home';

  @override
  String get tutorialHomeDesc =>
      'Your daily dashboard. See today\'s training, diet plan, and progress stats at a glance.';

  @override
  String get tutorialTrainingsTitle => 'Trainings';

  @override
  String get tutorialTrainingsDesc =>
      'View and complete your daily workouts. Track each exercise as you go.';

  @override
  String get tutorialDietsTitle => 'Diets';

  @override
  String get tutorialDietsDesc =>
      'Follow your personalized meal plan. Check off meals throughout the day.';

  @override
  String get tutorialCalendarTitle => 'Calendar';

  @override
  String get tutorialCalendarDesc =>
      'See your full schedule. Review past and upcoming trainings and meals.';

  @override
  String get tutorialChallengesTitle => 'Challenges';

  @override
  String get tutorialChallengesDesc =>
      'Earn achievements and track your streaks. Stay motivated with goals.';

  @override
  String get tutorialProfileTitle => 'Profile';

  @override
  String get tutorialProfileDesc =>
      'Tap the person icon in the top bar to view your profile, stats, and body metrics.';

  @override
  String get tutorialRecapTitle => 'Weekly Recap';

  @override
  String get tutorialRecapDesc =>
      'Open the menu (top-right) to find the weekly recap. Summarize your week for your coach.';

  @override
  String get tutorialFeedbackTitle => 'Feedback';

  @override
  String get tutorialFeedbackDesc =>
      'Also in the menu. Send questions, issues, or feedback directly to your coach.';

  @override
  String get tutorialNextButton => 'Next';

  @override
  String get tutorialDoneButton => 'Done';

  @override
  String tutorialStepProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get deleteAccountOption => 'Delete account';

  @override
  String get deleteAccountDescription =>
      'Permanently delete your account and all your data';

  @override
  String get deleteAccountDialogTitle => 'Delete your account?';

  @override
  String get deleteAccountDialogBody =>
      'This action is permanent and cannot be undone. Your profile, metrics, progress, plans, feedback, and uploaded files will be deleted.';

  @override
  String get deleteAccountConfirmHint => 'Type DELETE to confirm';

  @override
  String get deleteAccountConfirmWord => 'DELETE';

  @override
  String get deleteAccountConfirmButton => 'Delete account';

  @override
  String get deleteAccountCancelButton => 'Cancel';

  @override
  String get deleteAccountSuccessMessage => 'Account deleted successfully';

  @override
  String get deleteAccountErrorMessage =>
      'Could not delete account. Please try again.';

  @override
  String get dangerZoneTitle => 'Danger zone';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String notificationsBellLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Notifications, $count unread',
      zero: 'Notifications',
    );
    return '$_temp0';
  }

  @override
  String get notificationsEmpty => 'No notifications yet';

  @override
  String get notificationsMarkAllRead => 'Mark all';

  @override
  String get notificationsDeleteRead => 'Delete read';

  @override
  String get notificationsDeleteReadDialogTitle => 'Delete read notifications?';

  @override
  String get notificationsDeleteReadDialogBody =>
      'All notifications you have already read will be permanently deleted.';

  @override
  String get notificationsDeleteReadConfirm => 'Delete';

  @override
  String get exportWeeklyDietButton => 'Export weekly diet';

  @override
  String get exportDietButton => 'Export menu or shopping list';

  @override
  String get exportPeriodTitle => 'Choose a period';

  @override
  String get exportThisWeek => 'This week';

  @override
  String get exportFullMonth => 'Full month';

  @override
  String get exportMenu => 'Menu';

  @override
  String get dietPeriodEmpty => 'No diets are assigned in this period';

  @override
  String get monthlyDietPdfTitle => 'Monthly menu';

  @override
  String get monthlyShoppingListPdfTitle => 'Monthly shopping list';

  @override
  String get monthlyShoppingListEmpty =>
      'There are no ingredients in this month\'s meals';

  @override
  String get weeklyDietPdfTitle => 'Weekly diet';

  @override
  String get weeklyDietNoDiet => 'No diet assigned';

  @override
  String get weeklyDietIngredients => 'Ingredients';

  @override
  String get weeklyDietAlternatives => 'Alternative';

  @override
  String get weeklyDietPreparing => 'Preparing PDF…';

  @override
  String get weeklyDietEmpty => 'No diets are assigned this week';

  @override
  String get weeklyDietExportError =>
      'Could not generate the PDF. Please try again.';

  @override
  String get weeklyDietPrint => 'Print';

  @override
  String get weeklyDietShare => 'Share';

  @override
  String get weeklyExportFormatTitle => 'What do you want to export?';

  @override
  String get weeklyExportMenu => 'Weekly menu';

  @override
  String get weeklyExportShoppingList => 'Shopping list';

  @override
  String get weeklyVariantSelectorTitle => 'Choose alternatives';

  @override
  String get weeklyVariantMain => 'Main';

  @override
  String get weeklyGenerateShoppingList => 'Generate list';

  @override
  String get weeklyShoppingListPdfTitle => 'Shopping list';

  @override
  String get weeklyShoppingListEmpty =>
      'There are no ingredients in this week\'s meals';

  @override
  String get shoppingListSetupFirst => 'Pick your';

  @override
  String get shoppingListSetupSecond => 'alternatives.';

  @override
  String shoppingListMealsWithOptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'meals',
      one: 'meal',
    );
    return '$_temp0';
  }

  @override
  String get shoppingListMealsWithOptionsFoot => 'with alternatives';

  @override
  String get shoppingListSetupNote =>
      'The list is built from the option chosen for each meal.';

  @override
  String shoppingListQuestion(String day, String meal) {
    return '$day · $meal';
  }

  @override
  String shoppingListWeekRange(String start, String end) {
    return 'Week from $start to $end';
  }

  @override
  String get shoppingListResultFirst => 'Your list.';

  @override
  String get shoppingListResultSecondWeek => 'This week.';

  @override
  String get shoppingListResultSecondMonth => 'This month.';

  @override
  String shoppingListResultSecondWeekOf(String start) {
    return 'Week of $start.';
  }

  @override
  String shoppingListProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'products',
      one: 'product',
    );
    return '$_temp0';
  }

  @override
  String shoppingListCheckedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count checked',
      one: '$count checked',
    );
    return '$_temp0';
  }

  @override
  String get shoppingListShare => 'Share list';

  @override
  String get ingredientToTaste => 'to taste';

  @override
  String get ingredientUnitG => 'g';

  @override
  String get ingredientUnitMl => 'ml';

  @override
  String ingredientUnitPiece(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pieces',
      one: 'piece',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitTablespoon(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tablespoons',
      one: 'tablespoon',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitTeaspoon(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'teaspoons',
      one: 'teaspoon',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitHandful(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'handfuls',
      one: 'handful',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitSlice(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'slices',
      one: 'slice',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitPalm(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'palms',
      one: 'palm',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitFist(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'fists',
      one: 'fist',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitLadle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ladles',
      one: 'ladle',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitColdCutSlice(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cold cut slices',
      one: 'cold cut slice',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitGlass(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'glasses',
      one: 'glass',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitCup(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cups',
      one: 'cup',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitBowl(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'bowls',
      one: 'bowl',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitFinger(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'fingers',
      one: 'finger',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitPinch(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pinches',
      one: 'pinch',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitServing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'servings',
      one: 'serving',
    );
    return '$_temp0';
  }

  @override
  String get lastSetVideoReminderOption => 'Final-set video reminder';

  @override
  String get lastSetVideoReminderDescription =>
      'Warn before starting a final set that requires video';

  @override
  String get trainingSyncConflict => 'Conflict: review required';

  @override
  String get trainingSyncReceiptMissing => 'Confirmation missing: retry sync';

  @override
  String get trainingSyncBlocked => 'Sync blocked: action failed';

  @override
  String get trainingSyncFailed => 'Sync failed: retry sync';

  @override
  String get trainingFeedbackMissing =>
      'Feedback proof missing: review required';

  @override
  String get trainingFeedbackFailed => 'Feedback failed: review upload';

  @override
  String get trainingFeedbackWaiting => 'Waiting for feedback confirmation';

  @override
  String get trainingPendingSync => 'Pending sync';

  @override
  String get trainingRetryCompletion => 'Retry completion';

  @override
  String trainingPendingOverline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending completion',
      one: 'Pending completion',
    );
    return '$_temp0';
  }

  @override
  String get trainingMoreOptions => 'More options';

  @override
  String get trainingDiscardSession => 'Discard session';

  @override
  String get trainingNoticeClose => 'Dismiss notice';

  @override
  String get trainingPendingFinalize => 'Pending completion';

  @override
  String get trainingContinue => 'Continue training';

  @override
  String get trainingFinalize => 'Finish';

  @override
  String get trainingsContinueSessionButton => 'Continue session';

  @override
  String get trainingsRestDayFirst => 'Rest';

  @override
  String get trainingsRestDaySecond => 'day.';

  @override
  String get trainingsNoPlanFirst => 'No plan.';

  @override
  String get trainingsNoPlanSecond => 'Yet.';

  @override
  String get trainingsHistoryPreviousMonth => 'Previous month';

  @override
  String get trainingsHistoryNextMonth => 'Next month';

  @override
  String get trainingsTodayHeadlineFirst => 'Today you know';

  @override
  String get trainingsTodayHeadlineSecond => 'what to do.';

  @override
  String get trainingsFigureMinutesApprox => 'approx. min';

  @override
  String get trainingsHistoryDone => 'Done';

  @override
  String get trainingDraftRecoveryFailed =>
      'Draft recovery failed. Saved data remains available.';

  @override
  String get trainingLastSetVideoRequired =>
      'Complete each exercise and attach a video of its last set.';

  @override
  String trainingLastSetVideoMissingFor(String exercises) {
    return 'The last-set video is missing for: $exercises.';
  }

  @override
  String get trainingLastSetVideoOpenExercise => 'Go to exercise';

  @override
  String trainingFeedbackFailedFor(String exercises) {
    return 'The video could not be sent for: $exercises';
  }

  @override
  String trainingFeedbackWaitingFor(String exercises) {
    return 'Waiting for the video of: $exercises';
  }

  @override
  String get lastSetVideoPending => 'Video waiting to be sent';

  @override
  String get lastSetVideoSending => 'Sending the video';

  @override
  String get lastSetVideoSent => 'Video sent';

  @override
  String get lastSetVideoMissing => 'The last-set video is missing';

  @override
  String lastSetVideoFailed(String reason) {
    return 'The video could not be sent: $reason';
  }

  @override
  String lastSetVideoMemberFailed(String exercise, String reason) {
    return '$exercise: the video could not be sent ($reason)';
  }

  @override
  String get lastSetVideoReasonFileMissing =>
      'the file is no longer on this phone';

  @override
  String get lastSetVideoReasonTooLarge => 'the file is too large';

  @override
  String get lastSetVideoReasonUnsupported => 'the format is not supported';

  @override
  String get lastSetVideoReasonPreparation => 'the video could not be prepared';

  @override
  String get lastSetVideoReasonRejected => 'the server did not accept it';

  @override
  String get lastSetVideoRerecord => 'Record again';

  @override
  String lastSetVideoRerecordFor(String exercise) {
    return 'Record the video of $exercise again';
  }

  @override
  String get lastSetVideoRerecordFailed =>
      'The new video could not be saved. The previous one is still on this phone.';

  @override
  String get pendingEvidenceExerciseUnnamed => 'Exercise from a workout';

  @override
  String get pendingEvidenceExerciseGeneric => 'Exercise';

  @override
  String get pendingFeedbackError =>
      'The feedback could not be sent. Your evidence is kept; retry or review the upload.';

  @override
  String get pendingFeedbackQueuedRetry =>
      'It will retry on its own. Your evidence is kept.';

  @override
  String pendingEvidenceExercise(String exercise) {
    return 'Exercise: $exercise';
  }

  @override
  String get pendingUploadsOption => 'Pending uploads';

  @override
  String get pendingUploadsDescription =>
      'Review, retry or delete evidence that has not synced yet';

  @override
  String get pendingUploadsTitle => 'Pending uploads';

  @override
  String get pendingUploadsEmpty => 'There are no pending uploads';

  @override
  String pendingUploadAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attempts',
      one: '1 attempt',
    );
    return '$_temp0';
  }

  @override
  String get pendingUploadDelete => 'Delete';

  @override
  String get pendingUploadDeleteTitle => 'Delete this evidence?';

  @override
  String get pendingSyncDeleteTitle => 'Delete this unsynced change?';

  @override
  String get pendingUploadDeleteMessage =>
      'The progress action that depends on it will also be deleted.';

  @override
  String get pendingUploadRetry => 'Retry';

  @override
  String get pendingUploadQueuedStatus => 'Queued';

  @override
  String get pendingUploadUploadingStatus => 'Uploading';

  @override
  String get pendingUploadCompletedStatus => 'Completed';

  @override
  String get pendingUploadFailedStatus => 'Failed';

  @override
  String get lastSetReminderTitle => 'Final set';

  @override
  String lastSetReminderMessage(String exerciseName) {
    return 'We need a video of $exerciseName. You can attach it now or when the circuit ends.';
  }

  @override
  String get doNotShowAgain => 'Don\'t show again';

  @override
  String get attachAtEnd => 'At the end';

  @override
  String get attachNow => 'Attach now';

  @override
  String get recordNow => 'Record now';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String requiredCircuitVideos(String circuitName) {
    return '$circuitName · required videos';
  }

  @override
  String get setPerformanceMinutes => 'Minutes';

  @override
  String get circuitSaveError =>
      'The circuit could not be saved. Your data is still here; try again.';

  @override
  String get circuitLastRoundVideoSaveError =>
      'Couldn\'t save the video. The round is saved; we\'ll ask for it when you finish.';

  @override
  String get mediaPickerPermissionTitle => 'Permission required';

  @override
  String get mediaPickerPermissionMessage =>
      'Allow camera or gallery access in Settings and try again.';

  @override
  String get mediaPickerErrorTitle => 'The file could not be opened';

  @override
  String get mediaPickerErrorMessage =>
      'Try again or choose a file from the gallery.';

  @override
  String get mediaPickerFileMessage =>
      'The file could not be read or saved. Check the available storage and try again.';

  @override
  String get upcomingLastSetTitle => 'Get ready to record';

  @override
  String get upcomingLastSetMessage =>
      'The next set is the last one. You will need to record it.';

  @override
  String get currentLastSetMessage =>
      'Set up your phone and record the whole set. You\'ll log it afterwards.';

  @override
  String get currentLastSetTitle => 'Record this set';

  @override
  String get typedLastSetVideoTitle => 'Video missing';

  @override
  String get typedLastSetVideoMessage =>
      'Set noted. Attach its video to save it and complete the exercise.';

  @override
  String get lastSetRecordSet => 'Record set';

  @override
  String get lastSetUploadFromGallery => 'Upload from gallery';

  @override
  String get lastSetRegisterWithoutVideo => 'Log without video';

  @override
  String get lastSetVideoReady => 'Video ready';

  @override
  String lastSetVideoReadyWithDurationA11y(String duration) {
    return 'Video ready, duration $duration';
  }

  @override
  String get lastSetVideoRetake => 'Retake';

  @override
  String get lastSetVideoRemove => 'Remove';

  @override
  String get lastSetVideoSendsOnSave =>
      'The video will be sent when you save the set.';

  @override
  String get lastSetVideoSaveError =>
      'Could not save the video. The set was not logged; try again.';

  @override
  String get understood => 'Got it';

  @override
  String get attachLastSetVideo => 'Attach your final-set video';

  @override
  String get lastSetVideoRequiredDescription =>
      'It is required to complete this exercise.';

  @override
  String get lastSetVideoRecoveryError =>
      'We could not recover your last set\'s video. Record or choose it again.';

  @override
  String get videoReadyTitle => 'Video ready';

  @override
  String get optionalComment => 'Optional comment';

  @override
  String get changeVideo => 'Change';

  @override
  String get useVideo => 'Use video';

  @override
  String get dietHistoryTitle => 'Diet history';

  @override
  String get dietHistoryReadOnly =>
      'Read only. These copies do not change your current plan.';

  @override
  String get dietHistoryEmpty => 'No preserved copies for this date.';

  @override
  String get dietHistoryLegacy =>
      'Content available at migration; earlier edits may not be reflected.';

  @override
  String get dietHistoryMissing =>
      'Some recorded meals have no preserved historical detail:';

  @override
  String get dietHistoryLoadError =>
      'History could not be loaded. Close and try again.';

  @override
  String get pendingSyncFailuresTitle => 'Pending actions with errors';

  @override
  String get pendingSyncFailedStatus => 'Progress could not be synced';

  @override
  String get pendingSyncDeleteMessage =>
      'This pending action will be deleted. The local change will no longer be retried.';

  @override
  String get feedbackOfflineMessage =>
      'No internet connection. Your pending evidence is still saved.';

  @override
  String get pendingUploadPreparingStatus => 'Preparing file';

  @override
  String get pendingUploadProcessingStatus => 'Processing';

  @override
  String get pendingUploadLegacyRecovery =>
      'Local data from an earlier version has no verified owner. It is kept without sending. Contact support to verify its original account and recover it.';

  @override
  String get pendingSyncConflict =>
      'Some changes conflict. Your pending data is kept. Review the workout and explicitly discard old actions before recording your chosen change.';

  @override
  String get pendingSyncWaitsOwnVideo =>
      'It will be sent once the last-set video is uploaded.';

  @override
  String get pendingSyncWaitsBehindVideo =>
      'It will be sent after another exercise of this workout that is waiting for its video.';

  @override
  String get pendingSyncWaitsBehindDayVideo =>
      'It will be sent after other activity from this day that is waiting for a video.';

  @override
  String pendingUploadsCountSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending',
      one: '1 pending',
    );
    return '$_temp0';
  }

  @override
  String pendingUploadsErrorCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count failed',
      one: '1 failed',
    );
    return '$_temp0';
  }

  @override
  String get pendingUploadsNone => 'Nothing pending';

  @override
  String get pendingUploadsKicker => 'On this phone';

  @override
  String pendingUploadsHeroLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pending uploads',
      one: 'pending upload',
    );
    return '$_temp0';
  }

  @override
  String get pendingUploadsSectionEvidence => 'Evidence';

  @override
  String get pendingUploadsSectionSent => 'Sent';

  @override
  String get pendingUploadsEmptyFirst => 'All clear.';

  @override
  String get pendingUploadsEmptySecond => 'No uploads.';

  @override
  String get pendingUploadsEmptyBody =>
      'Every file stays on this phone until EXOM confirms it received it.';

  @override
  String get pendingMediaVideo => 'Feedback video';

  @override
  String get pendingMediaImage => 'Feedback image';

  @override
  String pendingUploadSendingBytes(int percent, String sent, String total) {
    return 'Sending $percent% · $sent of $total MB';
  }

  @override
  String pendingUploadSendingKilobytes(int percent, String sent, String total) {
    return 'Sending $percent% · $sent of $total KB';
  }

  @override
  String get pendingRetryFailed =>
      'The upload could not be retried. Your evidence is kept.';

  @override
  String get pendingRetryRequested => 'Retry requested.';

  @override
  String get pendingRetryNotStarted =>
      'The retry didn\'t complete. Your data is kept.';

  @override
  String get pendingDeleteIncomplete =>
      'The deletion was not completed. Your data is kept.';

  @override
  String get pendingDeleteDone => 'Evidence deleted.';

  @override
  String get pendingSyncDeleteDone => 'Action deleted.';

  @override
  String get progressPhotosTitle => 'Progress photos';

  @override
  String get progressPhotosEntry => 'Progress photos';

  @override
  String get progressPhotosLoading => 'Loading progress photos';

  @override
  String get progressPhotosLoadError => 'Could not load progress photos';

  @override
  String get progressPhotosRetry => 'Try again';

  @override
  String get progressPhotosRecoveryError =>
      'We could not recover the selected photo. Try selecting it again.';

  @override
  String get progressPhotosEmpty => 'No progress photo sessions yet';

  @override
  String get progressPhotosNewSession => 'New session';

  @override
  String get progressPhotosCreateSession => 'Create incomplete session';

  @override
  String get progressPhotosLoadMore => 'Load more';

  @override
  String get progressPhotosLoadingMore => 'Loading more…';

  @override
  String get progressPhotosChooseSource => 'Choose image source';

  @override
  String get progressPhotosCamera => 'Camera';

  @override
  String get progressPhotosGallery => 'Gallery';

  @override
  String get progressPhotosFront => 'Front';

  @override
  String get progressPhotosLeft => 'Left side';

  @override
  String get progressPhotosRight => 'Right side';

  @override
  String get progressPhotosBack => 'Back';

  @override
  String get progressPhotosComplete => 'Complete';

  @override
  String get progressPhotosIncomplete => 'Incomplete session';

  @override
  String get progressPhotosMissing => 'Missing';

  @override
  String progressPhotosAdd(String view) {
    return 'Add $view';
  }

  @override
  String progressPhotosReplace(String view) {
    return 'Replace $view';
  }

  @override
  String get progressPhotosAddShort => 'Add';

  @override
  String get progressPhotosReplaceShort => 'Replace';

  @override
  String get progressPhotosReplaceTitle => 'Replace active photo?';

  @override
  String progressPhotosReplaceMessage(String view) {
    return 'The active $view photo will be replaced only if it is still current.';
  }

  @override
  String get progressPhotosReplaceConfirm => 'Replace';

  @override
  String get progressPhotosPending => 'Pending upload';

  @override
  String get progressPhotosSynchronizing => 'Synchronizing';

  @override
  String get progressPhotosConfirmed => 'Confirmed';

  @override
  String get progressPhotosConfirmedCleanup => 'Confirmed; cleaning local copy';

  @override
  String get progressPhotosFailed => 'Upload failed; local photo retained';

  @override
  String get progressPhotosConflict =>
      'Replacement needs review; local photo retained';

  @override
  String progressPhotosEnlarge(String view) {
    return 'Enlarge $view';
  }

  @override
  String get progressPhotosCloseImage => 'Close image';

  @override
  String get progressPhotosCreateError => 'Could not create the photo session';

  @override
  String get progressPhotosRefresh => 'Refresh progress photos';

  @override
  String get progressPhotosReviewReplacement => 'Review replacement';

  @override
  String get progressPhotosRebaseTitle => 'Use the current active photo?';

  @override
  String get progressPhotosRebaseMessage =>
      'Your retained local photo will replace the current active photo only if it is still current. No new upload will be created.';

  @override
  String get progressPhotosRebaseConfirm => 'Rebase replacement';

  @override
  String get progressPhotosDiscard => 'Discard';

  @override
  String get progressPhotosDiscardTitle => 'Discard retained local photo?';

  @override
  String get progressPhotosDiscardMessage =>
      'This permanently removes the retained local photo and stops its upload. This cannot be undone.';

  @override
  String get progressPhotosDiscardConfirm => 'Discard';

  @override
  String get progressPhotosHeadlineFirst => 'Look back.';

  @override
  String get progressPhotosHeadlineSecond => 'Keep going.';

  @override
  String progressPhotosLastSession(String date) {
    return 'Last session: $date';
  }

  @override
  String get progressPhotosEmptyFirst => 'No photos.';

  @override
  String get progressPhotosEmptySecond => 'Yet.';

  @override
  String progressPhotosRetryView(String view) {
    return 'Retry $view photo';
  }

  @override
  String progressPhotosDiscardView(String view) {
    return 'Discard $view photo';
  }

  @override
  String progressPhotosSourceKicker(String view, String date) {
    return '$view · $date';
  }

  @override
  String get executionPrepareTitle => 'Get ready';

  @override
  String get executionPrepareBody =>
      'Your exercise timer starts after the countdown.';

  @override
  String executionPrepareCountdown(int seconds) {
    return 'Starting in $seconds seconds';
  }

  @override
  String get executionPrepareCancel => 'Cancel';

  @override
  String get executionPrepareUnitSeconds => 's';

  @override
  String inputExample(String value) {
    return 'Eg: $value';
  }

  @override
  String get activeCircuitContextMissing =>
      'The circuit could not be opened. Go back to the workout and try again.';

  @override
  String get activeExerciseContextMissing =>
      'The exercise could not be opened. Go back to the workout and try again.';

  @override
  String get selectTrainingExecution => 'Select training execution';

  @override
  String get recoverSavedExerciseDraft => 'Recover saved exercise draft';

  @override
  String get restoreSavedSetsNewExecution =>
      'Restore saved sets in a new execution';

  @override
  String get newTrainingExecution => 'New execution';

  @override
  String trainingExecutionLabel(int number) {
    return 'Session $number';
  }

  @override
  String get quarantinedWorkoutNotice =>
      'Saved workout data from an unknown account or date is kept on this device. It cannot be restored automatically; contact support to recover it.';

  @override
  String get notificationChannelName => 'EXOM Notifications';

  @override
  String get bootstrapErrorMessage =>
      'The app could not start. Please try again.';

  @override
  String get errorRequestFailed =>
      'The request could not be completed. Please try again.';

  @override
  String get errorBadRequest =>
      'The data sent is not valid. Check it and try again.';

  @override
  String get errorConflict =>
      'The data was changed elsewhere. Refresh and try again.';

  @override
  String get errorRateLimited =>
      'Too many attempts. Wait a moment and try again.';

  @override
  String get errorSyncConflictReview =>
      'Conflicting changes need your review before syncing.';

  @override
  String get errorSyncVersionConflict =>
      'Your progress was changed on another device. Review the data before continuing.';

  @override
  String get errorSyncHistoryAmbiguous =>
      'We could not determine which workout this progress belongs to. Your data is kept for review.';

  @override
  String get errorSyncReceiptMissing =>
      'The server did not confirm the save. Your data is kept; please try again.';

  @override
  String get errorFeedbackDiscarded =>
      'The attached material was discarded before it was sent.';

  @override
  String get errorSyncFailed =>
      'Sync failed. Your data is kept on this device.';

  @override
  String get errorCompressionCancelled => 'Preparing the file was cancelled.';

  @override
  String get errorCompressionInvalidInput =>
      'The selected file cannot be processed.';

  @override
  String get errorCompressionTimeout =>
      'Preparing the file took too long. Please try again.';

  @override
  String get errorCompressionBusy =>
      'Another file is already being prepared. Wait for it to finish.';

  @override
  String get errorCompressionFailed =>
      'The file could not be prepared. Please try again.';

  @override
  String get errorUploadExpired => 'The upload expired. Please try again.';

  @override
  String get errorUploadObjectMissing =>
      'The file did not reach the server. Upload it again.';

  @override
  String get errorFileMissing =>
      'The file is no longer on this phone. Record it again or choose another one.';

  @override
  String get errorLastSetVideoRequired => 'The last-set video is missing.';

  @override
  String get errorLastSetFeedbackPending =>
      'The last-set video has not been confirmed yet.';

  @override
  String get errorLastSetFeedbackInvalid =>
      'The last-set video does not match this session. Record it again.';

  @override
  String get errorUploadSessionChanged =>
      'The account changed during the upload. Sign in with the original account to continue.';

  @override
  String get errorUploadOperationConflict =>
      'Another upload is in progress for this item. Try again later.';

  @override
  String get authOperationError =>
      'The account operation could not be completed. Please try again.';

  @override
  String get authUserDisabled =>
      'Your account has been deactivated by an administrator. Contact your coach.';

  @override
  String get authCredentialAlreadyInUse =>
      'This social sign-in is already linked to another account. Sign in with your original method and try again.';

  @override
  String get authNoCurrentUser =>
      'We could not keep your session to complete the link. Please try again.';

  @override
  String get authInvalidCredential =>
      'The social credential has expired. Repeat the linking process.';

  @override
  String get homeLoadError =>
      'The summary could not be loaded. Please try again.';

  @override
  String get metricsDayLoading => 'Loading the day…';

  @override
  String get metricsDayLoadError =>
      'We could not load the metrics for this day';

  @override
  String get metricsSaveError =>
      'The measurements could not be saved. Please try again.';

  @override
  String get feedbackOperationError =>
      'The operation could not be completed. Please try again.';

  @override
  String get notificationsLoadError =>
      'Notifications could not be loaded. Please try again.';

  @override
  String get profileOperationError =>
      'The profile operation could not be completed. Please try again.';

  @override
  String get profileHeadlineFirst => 'Look back.';

  @override
  String get profileHeadlineSecond => 'Keep going.';

  @override
  String profileStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day streak',
      one: '1-day streak',
    );
    return '$_temp0';
  }

  @override
  String get profileChangePhotoA11y => 'Change profile photo';

  @override
  String get profileAvatarSending => 'Sending profile photo';

  @override
  String profileWeightSince(String value) {
    return 'from $value';
  }

  @override
  String profileGoalShare(String percent) {
    return '$percent of goal';
  }

  @override
  String profileGoalValue(String value) {
    return 'Goal: $value';
  }

  @override
  String get profileIndexMetrics => 'Update weight and measurements';

  @override
  String get profileEmptyFirst => 'No data';

  @override
  String get profileEmptySecond => 'yet.';

  @override
  String profileMeasurementsUpdated(String date) {
    return 'Measurements · last updated $date';
  }

  @override
  String get profileGoalSheetFirst => 'Muscle mass';

  @override
  String get profileGoalSheetSecond => 'goal';

  @override
  String profileGoalLatest(String value) {
    return 'Latest measurement: $value';
  }

  @override
  String profileGoalDecrease(String step) {
    return 'Subtract $step';
  }

  @override
  String profileGoalIncrease(String step) {
    return 'Add $step';
  }

  @override
  String get profileGoalInvalid => 'Enter a goal greater than 0.';

  @override
  String get profileGoalEditA11y => 'Edit muscle mass goal';

  @override
  String get profileHoursUnit => 'h';

  @override
  String get recapSaveError =>
      'The weekly recap could not be saved. Please try again.';

  @override
  String get recapLoadError =>
      'Weekly recaps could not be loaded. Please try again.';

  @override
  String get recapDetailLoadError =>
      'The weekly recap could not be loaded. Please try again.';

  @override
  String get activeExerciseSaveError =>
      'The exercise data could not be saved. Please try again.';

  @override
  String get trainingProgressSaveError =>
      'The workout progress could not be saved. Please try again.';

  @override
  String get notificationChannelDescription =>
      'Important EXOM alerts and reminders';

  @override
  String optionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count options',
      one: '$count option',
    );
    return '$_temp0';
  }

  @override
  String get chooseAnOption => 'Choose an option';

  @override
  String get recapDetailTitle => 'Recap details';

  @override
  String get recapDetailHeadlineFirst => 'Look back.';

  @override
  String get recapDetailHeadlineSecond => 'Keep going.';

  @override
  String recapReviewedOn(String date) {
    return 'Reviewed on $date';
  }

  @override
  String get recapNewCoachComment => 'New comment from your coach';

  @override
  String get recapCoachCommentTitle => 'Comment from your coach';

  @override
  String get recapBadgeNew => 'New';

  @override
  String recapFeedbackSentOn(String date) {
    return 'Sent on $date';
  }

  @override
  String get recapFeedbackPendingRead => 'Pending read';

  @override
  String recapFeedbackReadOn(String date) {
    return 'Read on $date';
  }

  @override
  String todayWithLabel(String label) {
    return 'Today: $label';
  }

  @override
  String get errorTitle => 'Error';

  @override
  String get completeLastSetOpenExercise =>
      'Open the exercise to complete the last set and attach its video.';

  @override
  String circuitSummary(int rounds, int exerciseCount) {
    String _temp0 = intl.Intl.pluralLogic(
      rounds,
      locale: localeName,
      other: '$rounds rounds',
      one: '$rounds round',
    );
    String _temp1 = intl.Intl.pluralLogic(
      exerciseCount,
      locale: localeName,
      other: '$exerciseCount exercises',
      one: '$exerciseCount exercise',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get registeredSetsToday => 'Sets logged today';

  @override
  String get editData => 'Edit data';

  @override
  String get timerFinished => 'Time is up';

  @override
  String timerNowAction(String action) {
    return 'Now: $action';
  }

  @override
  String get timerLogSetWhenDone => 'Log the set when you finish.';

  @override
  String timerSegmentRemaining(String segment, String total) {
    return 'Segment: $segment · Total remaining: $total';
  }

  @override
  String timerNextAction(String action) {
    return 'Next: $action';
  }

  @override
  String get timerRunning => 'Running';

  @override
  String get timerPaused => 'Paused';

  @override
  String get timerReady => 'Ready';

  @override
  String get timerPause => 'Pause';

  @override
  String get timerResume => 'Resume';

  @override
  String get timerStart => 'Start timer';

  @override
  String get timerReset => 'Reset timer';

  @override
  String get recapSignInRequired => 'Sign in to view the recap.';

  @override
  String authMissingEmailForLink(String provider) {
    return 'We could not identify the email of this $provider account. Sign in with your current method and try again.';
  }

  @override
  String get authLinkRequestExpired =>
      'The linking request has expired. Please try again.';

  @override
  String get activeExerciseOtherExecution =>
      'A saved workout belongs to another execution. Choose which one to keep before continuing.';

  @override
  String get navTabChallengesA11y => 'Challenges';

  @override
  String get navTabTrainingsA11y => 'Train';

  @override
  String get navTabHomeA11y => 'Home';

  @override
  String get navTabDietsA11y => 'Diets';

  @override
  String get navTabCalendarA11y => 'Calendar';

  @override
  String get navTabChallengesLabel => 'Challenges';

  @override
  String get navTabTrainingsLabel => 'Train';

  @override
  String get navTabHomeLabel => 'Home';

  @override
  String get navTabDietsLabel => 'Diets';

  @override
  String get navTabCalendarLabel => 'Calendar';

  @override
  String get shellMenuTooltip => 'Menu';

  @override
  String get syncStatusSavedOnDevice => 'Saved on this phone';

  @override
  String get syncStatusPending => 'Waiting to sync';

  @override
  String get syncStatusSending => 'Sending';

  @override
  String get syncStatusConfirmed => 'Confirmed';

  @override
  String get syncStatusFailed => 'Could not sync';

  @override
  String get buttonBusyA11y => 'In progress';

  @override
  String get sheetBarrierA11y => 'Close sheet';

  @override
  String get noticeUnreadA11y => 'Unread';

  @override
  String get homeStartSessionButton => 'Start session';

  @override
  String get homeContinueSessionButton => 'Continue session';

  @override
  String get homeSessionDone => 'Done';

  @override
  String get homeSessionUnfinished => 'Not finished';

  @override
  String get homeRestDayTitle => 'Rest';

  @override
  String get homeRestDayToday => 'No training assigned for today.';

  @override
  String get homeRestDayOther => 'No training assigned for this day.';

  @override
  String homeFactSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '1 session',
    );
    return '$_temp0';
  }

  @override
  String homeFactExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
    );
    return '$_temp0';
  }

  @override
  String homeFactExercisesProgress(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done of $total exercises',
      one: '$done of 1 exercise',
    );
    return '$_temp0';
  }

  @override
  String homeFactDuration(int minutes) {
    return 'About $minutes min';
  }

  @override
  String homeFactSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String homeProgramWeek(int week) {
    return 'week $week';
  }

  @override
  String homeProgramWeekDay(int week, int day) {
    return 'week $week, day $day';
  }

  @override
  String homeMealsDone(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done of $total meals done',
      one: '$done of 1 meal done',
    );
    return '$_temp0';
  }

  @override
  String homeRemainingKcal(String kcal) {
    return '$kcal kcal left';
  }

  @override
  String homeStreakRow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day streak',
      one: '1-day streak',
      zero: 'No active streak',
    );
    return '$_temp0';
  }

  @override
  String homeWeekDayToday(String day) {
    return '$day, today';
  }

  @override
  String homeWeekDayDone(String day) {
    return '$day, session done';
  }

  @override
  String homeWeekDayPending(String day) {
    return '$day, session pending';
  }

  @override
  String homeWeekDayMissed(String day) {
    return '$day, session not done';
  }

  @override
  String get homeRestHeadlineFirst => 'Rest.';

  @override
  String get homeRestHeadlineSecond => 'It counts too.';

  @override
  String get homeNoPlanBody =>
      'Once they do, you will see each day\'s session here.';

  @override
  String get homeOfflineSavedData => 'Offline · saved data';

  @override
  String get homeWeekTitle => 'Your week';

  @override
  String homeWeekSessionsDone(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done of $total sessions done',
      one: '$done of 1 session done',
    );
    return '$_temp0';
  }

  @override
  String homeWeekSessionsDoneFoot(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'sessions done',
      one: 'session done',
    );
    return '$_temp0';
  }

  @override
  String get homeStreakRowFoot => 'Challenges and achievements';

  @override
  String homeStreakDaysUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String homeFigureExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'exercises',
      one: 'exercise',
    );
    return '$_temp0';
  }

  @override
  String homeFigureSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'sets',
      one: 'set',
    );
    return '$_temp0';
  }

  @override
  String get homeFigureMinutes => 'min approx.';

  @override
  String get homeFigureMinutesLeft => 'min left';

  @override
  String get homeLoadingLabel => 'Loading today\'s summary';

  @override
  String trainingDetailExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
    );
    return '$_temp0';
  }

  @override
  String trainingDetailSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String trainingDetailDuration(int minutes) {
    return 'about $minutes min';
  }

  @override
  String trainingDetailPrescription(int sets, String prescription, int rest) {
    return '$sets × $prescription · rest $rest s';
  }

  @override
  String trainingDetailPrevious(String value) {
    return 'Last time $value';
  }

  @override
  String trainingDetailReps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reps',
      one: '1 rep',
    );
    return '$_temp0';
  }

  @override
  String trainingDetailSetsProgress(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done of $total sets',
      one: '$done of 1 set',
    );
    return '$_temp0';
  }

  @override
  String trainingDetailToday(String value) {
    return 'Today $value';
  }

  @override
  String trainingDetailNextAction(String name) {
    return 'Next: $name';
  }

  @override
  String get trainingDetailCompletionSavedPending =>
      'Saved on this phone · waiting to sync';

  @override
  String get trainingDetailSessionFinished => 'Finished';

  @override
  String trainingDetailExercisesDone(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done of $total done',
      one: '$done of 1 done',
    );
    return '$_temp0';
  }

  @override
  String get trainingDetailProgressKicker => 'Session progress';

  @override
  String trainingDetailSetsDoneOf(int done, int total) {
    return '$done of $total';
  }

  @override
  String trainingDetailSetsDoneLabel(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'sets done',
      one: 'set done',
    );
    return '$_temp0';
  }

  @override
  String trainingDetailProgressSemantics(
    int done,
    int total,
    int setsDone,
    int setsTotal,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total exercises done',
      one: '1 exercise done',
    );
    String _temp1 = intl.Intl.pluralLogic(
      setsTotal,
      locale: localeName,
      other: '$setsTotal sets done',
      one: '1 set done',
    );
    return '$done of $_temp0, $setsDone of $_temp1';
  }

  @override
  String get activeExerciseCloseA11y => 'Close exercise';

  @override
  String activeExercisePosition(int current, int total) {
    return 'Exercise $current of $total';
  }

  @override
  String activeExerciseSetOf(int current, int total) {
    return 'Set $current of $total';
  }

  @override
  String get activeExerciseUnitReps => 'reps';

  @override
  String get activeExerciseUnitSeconds => 's';

  @override
  String get activeExerciseUnitMinutes => 'min';

  @override
  String activeExerciseRir(int rir) {
    return 'RIR $rir';
  }

  @override
  String activeExerciseTargetA11y(String target) {
    return 'Target: $target';
  }

  @override
  String activeExerciseYourWeight(String weight) {
    return 'Your weight: $weight';
  }

  @override
  String get activeExerciseNoPrevious => 'No previous data';

  @override
  String activeExerciseRestAfter(int seconds) {
    return 'Rest afterwards: $seconds s';
  }

  @override
  String get activeExerciseSetsA11y => 'Sets of this exercise';

  @override
  String get activeExerciseSetNow => 'Now';

  @override
  String get activeExerciseSetDone => 'Done';

  @override
  String activeExerciseSetChipDoneA11y(int setNumber, String value) {
    return 'Set $setNumber: $value, saved on this phone';
  }

  @override
  String activeExerciseSetChipPendingVideoA11y(int setNumber, String value) {
    return 'Set $setNumber: $value, waiting for its video';
  }

  @override
  String activeExerciseSetChipNowA11y(int setNumber) {
    return 'Set $setNumber, now';
  }

  @override
  String activeExerciseSetChipNextA11y(int setNumber, String value) {
    return 'Set $setNumber, $value';
  }

  @override
  String activeExerciseSetSavedStatus(int setNumber, String status) {
    return 'Set $setNumber · $status';
  }

  @override
  String get activeExerciseTechniqueButton => 'View technique';

  @override
  String get activeExerciseTechniqueClose => 'Close';

  @override
  String get activeExerciseLogSetButton => 'Log set';

  @override
  String activeExerciseRestNext(int setNumber, String target) {
    return 'Next: Set $setNumber · $target';
  }

  @override
  String activeExerciseRestNextWithWeight(
    int setNumber,
    String target,
    String weight,
  ) {
    return 'Next: Set $setNumber · $target · your weight $weight';
  }

  @override
  String activeExerciseRestExtend(int seconds) {
    return '+$seconds s';
  }

  @override
  String get activeExerciseRestSkip => 'Skip rest';

  @override
  String activeExerciseRestRemainingA11y(String time) {
    return 'Rest, $time left';
  }

  @override
  String get activeExerciseRestTenSecondsA11y => '10 seconds of rest left';

  @override
  String get activeExerciseRestFinishedA11y => 'Rest finished';

  @override
  String activeExerciseSetOfLine(int total) {
    return 'of $total.';
  }

  @override
  String get activeExerciseTargetCaption => 'set target';

  @override
  String get activeExerciseYourWeightLabel => 'Your weight';

  @override
  String activeExerciseLastTimeA11y(String performance) {
    return 'Last time: $performance';
  }

  @override
  String get activeExerciseRestHeadline => 'Rest.';

  @override
  String activeExerciseRestThenSet(int setNumber) {
    return 'Then, set $setNumber.';
  }

  @override
  String activeExerciseRestThenExercise(String exercise) {
    return 'Then, $exercise.';
  }

  @override
  String get activeExerciseRestExerciseDone => 'Exercise completed.';

  @override
  String get activeExerciseNextLabel => 'Next';

  @override
  String get activeExerciseRestNextWeightLabel => 'your weight';

  @override
  String setSheetExerciseKicker(String exercise) {
    return '$exercise · log';
  }

  @override
  String get lastSetVideoRemindMe => 'Remind me';

  @override
  String lastSetVideoSheetKicker(String exercise, int setNumber) {
    return '$exercise · set $setNumber';
  }

  @override
  String lastSetVideoChosenSet(int setNumber, String performance) {
    return 'Set $setNumber · $performance';
  }

  @override
  String get changeVideoA11y => 'Change video';

  @override
  String videoReadyWithDurationA11y(String duration) {
    return 'Video ready, duration $duration';
  }

  @override
  String setSheetObjective(String objective) {
    return 'Target $objective';
  }

  @override
  String setSheetObjectiveWithPrevious(String objective, String previous) {
    return 'Target $objective — Last time $previous';
  }

  @override
  String setSheetSameAsPrevious(String value) {
    return 'Same as last time · $value';
  }

  @override
  String get setSheetRepsLabel => 'Reps';

  @override
  String get setSheetSecondsLabel => 'Seconds';

  @override
  String get setSheetWeightLabel => 'Weight';

  @override
  String get setSheetWeightKgA11y => 'Weight in kilograms';

  @override
  String get setSheetWeightLbA11y => 'Weight in pounds';

  @override
  String setSheetWeightHint(String step) {
    return 'steps of $step · tap the number to type';
  }

  @override
  String setSheetWeightStep(String step) {
    return '± $step';
  }

  @override
  String get setSheetRirLabel => 'RIR';

  @override
  String setSheetRirChipA11y(int value) {
    return 'RIR $value';
  }

  @override
  String get setSheetRirFivePlusA11y => 'RIR 5 or more';

  @override
  String get setSheetRepsDecrement => 'One rep less';

  @override
  String get setSheetRepsIncrement => 'One rep more';

  @override
  String setSheetSecondsDecrement(int step) {
    return '$step seconds less';
  }

  @override
  String setSheetSecondsIncrement(int step) {
    return '$step seconds more';
  }

  @override
  String get setSheetMinutesDecrement => 'One minute less';

  @override
  String get setSheetMinutesIncrement => 'One minute more';

  @override
  String setSheetWeightDecrement(String step) {
    return 'Subtract $step';
  }

  @override
  String setSheetWeightIncrement(String step) {
    return 'Add $step';
  }

  @override
  String get setSheetSave => 'Save set';

  @override
  String setInputNotANumber(String value, String example) {
    return 'Can’t read “$value”. Enter a number, e.g. $example';
  }

  @override
  String setInputWeightAmbiguous(String value, String example) {
    return '“$value” is ambiguous. Use one decimal point, e.g. $example';
  }

  @override
  String setInputTooManyDecimals(String example) {
    return 'Two decimals at most, e.g. $example';
  }

  @override
  String setInputNotInteger(String example) {
    return 'Must be a whole number, e.g. $example';
  }

  @override
  String setInputAboveMax(String max) {
    return 'Maximum $max';
  }

  @override
  String get circuitCloseA11y => 'Close circuit';

  @override
  String circuitRoundOf(int current, int total) {
    return 'Round $current of $total';
  }

  @override
  String exomStepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String exomChartSummary(int count, String last) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count points, latest value $last',
      one: '1 point, latest value $last',
      zero: 'No data',
    );
    return '$_temp0';
  }

  @override
  String get circuitThisRound => 'This round';

  @override
  String get circuitNotLogged => 'Not logged';

  @override
  String circuitRowDoneA11y(String name, String value) {
    return '$name: $value, saved on this phone';
  }

  @override
  String circuitRowNotLoggedA11y(String name) {
    return '$name: not logged';
  }

  @override
  String circuitRowNowA11y(String name) {
    return '$name: now';
  }

  @override
  String circuitRowNowWithTargetA11y(String name, String target) {
    return '$name: now, $target';
  }

  @override
  String circuitRowNextA11y(String name, String target) {
    return '$name: later, $target';
  }

  @override
  String circuitRowLaterA11y(String name) {
    return '$name: later';
  }

  @override
  String circuitRoundRestAfter(int seconds) {
    return 'Round rest afterwards: $seconds s';
  }

  @override
  String get circuitEndsAfter => 'Then: end of the circuit';

  @override
  String get circuitFinalRestTitle => 'Last rest';

  @override
  String circuitRoundDone(int round) {
    return 'Round $round done';
  }

  @override
  String circuitNextExercise(String name, String target) {
    return 'Next: $name · $target';
  }

  @override
  String circuitNextExerciseWithWeight(
    String name,
    String target,
    String weight,
  ) {
    return 'Next: $name · $target · your weight $weight';
  }

  @override
  String circuitNextRound(int round, String name) {
    return 'Next: Round $round · $name';
  }

  @override
  String get circuitAfterRestEnd => 'Then: end of the circuit';

  @override
  String get circuitFinishButton => 'Finish circuit';

  @override
  String get circuitReadyTitle => 'All rounds done';

  @override
  String circuitSheetTitle(String name, int round) {
    return '$name · Round $round';
  }

  @override
  String circuitSavedStatus(String name, int round, String status) {
    return '$name, round $round · $status';
  }

  @override
  String circuitStepExercise(String name) {
    return '$name.';
  }

  @override
  String circuitStepPosition(int current, int total) {
    return 'Exercise $current of $total.';
  }

  @override
  String get circuitTargetLabel => 'Target';

  @override
  String circuitTargetLabelWithRir(int rir) {
    return 'Target · RIR $rir';
  }

  @override
  String get exerciseLastTimeLabel => 'Last time';

  @override
  String circuitRoundLogged(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done of $total logged',
      one: '$done of 1 logged',
    );
    return '$_temp0';
  }

  @override
  String get circuitRowLater => 'Later';

  @override
  String get progressTitle => 'Progress';

  @override
  String get progressSubtitle => 'Weight, measures and photos';

  @override
  String get progressHeadlineFirst => 'Look back.';

  @override
  String get progressHeadlineSecond => 'Keep going.';

  @override
  String get progressLatestMeasures => 'Latest measurements';

  @override
  String get progressAddMeasure => 'Add measurement';

  @override
  String progressOnDate(String date) {
    return 'on $date';
  }

  @override
  String progressDeltaLess(String amount, String period) {
    return '$amount less in $period';
  }

  @override
  String progressDeltaMore(String amount, String period) {
    return '$amount more in $period';
  }

  @override
  String progressDeltaSame(String period) {
    return 'No change in $period';
  }

  @override
  String progressPeriodWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '1 week',
    );
    return '$_temp0';
  }

  @override
  String progressPeriodDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String progressChartSemantics(
    String from,
    String to,
    String start,
    String end,
  ) {
    return 'Weight from $from to $to: $start to $end';
  }

  @override
  String get progressChartEmpty => 'Log at least two weights to see the chart.';

  @override
  String get progressWeightEmpty => 'You have not logged your weight yet.';

  @override
  String get progressMeasuresEmpty => 'No measurements logged yet.';

  @override
  String progressMeasureSide(String measure, String side) {
    return '$measure · $side';
  }

  @override
  String get progressLoading => 'Loading your progress';

  @override
  String get progressHistoryError => 'We could not load your progress.';

  @override
  String get progressHistoryOffline =>
      'No connection. Connect to see your progress.';

  @override
  String get progressCachedBanner => 'Offline · saved data';

  @override
  String get progressLatestUnavailableOffline =>
      'Your latest record\'s measurements aren\'t available offline.';

  @override
  String get progressLatestUnavailableError =>
      'Couldn\'t load your latest record\'s measurements.';

  @override
  String get noticesScreenTitle => 'Notifications';

  @override
  String get noticesEmptyFirst => 'All';

  @override
  String get noticesEmptySecond => 'caught up.';

  @override
  String get noticeTimeNow => 'now';

  @override
  String noticeTimeMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String noticeTimeHours(int hours) {
    return '$hours h';
  }

  @override
  String noticeTimeDays(int days) {
    return '$days d';
  }

  @override
  String get noticesUnreadHero => 'unread';

  @override
  String get noticesAllCaughtUp => 'All caught up';

  @override
  String get noticesGroupToday => 'Today';

  @override
  String get noticesGroupThisWeek => 'This week';

  @override
  String get noticesGroupEarlier => 'Earlier';

  @override
  String get videoPlayerPause => 'Pause';

  @override
  String get videoPlayerPlay => 'Play';

  @override
  String get videoPlayerProgress => 'Video progress';

  @override
  String get videoPlayerRewind5 => 'Rewind 5 s';

  @override
  String get videoPlayerForward5 => 'Forward 5 s';

  @override
  String calendarMonthTitleLabel(String month) {
    return '$month, choose month and year';
  }

  @override
  String get calendarHeroTrainingFirst => 'Your month,';

  @override
  String get calendarHeroTrainingSecond => 'organized.';

  @override
  String get calendarHeroTrainingFoot => 'sessions done';

  @override
  String get calendarHeroDietFirst => 'Your meals.';

  @override
  String get calendarHeroDietSecond => 'No improvising.';

  @override
  String get calendarHeroDietFoot => 'meals this week';

  @override
  String get calendarHeroNoSessions => 'sessions';

  @override
  String calendarHeroNoSessionsFoot(String year) {
    return '$year · no sessions scheduled';
  }

  @override
  String calendarWeekTrainings(String done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total workouts',
      one: '$total workout',
    );
    return '$done of $_temp0 this week';
  }

  @override
  String get calendarEmptyMonthFirst => 'No activities';

  @override
  String get calendarEmptyMonthSecond => 'this month.';

  @override
  String get calendarOfflineFirst => 'Offline.';

  @override
  String get calendarOfflineSecond => 'Nothing is lost.';

  @override
  String get calendarOfflineMessage =>
      'Offline. The calendar could not be loaded.';

  @override
  String get calendarRestDayFacts => 'No training assigned.';

  @override
  String calendarActiveChallengesToday(int count, String figure) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$figure active challenges today',
      one: '$figure active challenge today',
    );
    return '$_temp0';
  }

  @override
  String calendarDayWithChallenge(String day) {
    return '$day, with a challenge';
  }

  @override
  String calendarDayDietDone(String day) {
    return '$day, diet completed';
  }

  @override
  String calendarDayDietPending(String day) {
    return '$day, diet pending';
  }

  @override
  String calendarDayDietMissed(String day) {
    return '$day, diet not completed';
  }

  @override
  String get calendarMonthPickerKicker => 'Choose month and year';

  @override
  String get calendarPreviousYear => 'Previous year';

  @override
  String get calendarNextYear => 'Next year';

  @override
  String get calendarExportPeriodKicker => 'Diets · calendar';

  @override
  String get calendarExportPeriodFirst => 'Choose';

  @override
  String get calendarExportPeriodSecond => 'a period';

  @override
  String get calendarExportFormatFirst => 'What do you want';

  @override
  String get calendarExportFormatSecond => 'to export?';

  @override
  String get dietHeadlineFirst => 'Your meals.';

  @override
  String get dietHeadlineSecond => 'No improvising.';

  @override
  String get dietEmptyHeadlineFirst => 'No plan.';

  @override
  String get dietEmptyHeadlineSecond => 'For now.';

  @override
  String get dietLeftKicker => 'Left to eat';

  @override
  String dietOfTotalKcal(int total) {
    return 'of $total kcal';
  }

  @override
  String get mealOptionsLabel => 'Options';

  @override
  String get mealDoneStatus => 'Done';

  @override
  String get feedbackUploadPreparingBody =>
      'It is saved on this phone before it is sent.';

  @override
  String get feedbackUploadProcessingTitle => 'Sent · processing in EXOM';

  @override
  String get feedbackUploadProcessingBody =>
      'Not confirmed yet. You can close the app.';

  @override
  String get feedbackUploadConfirmedBody => 'Your coach can review it now.';

  @override
  String get feedbackUploadFailedTitle => 'Couldn\'t send it.';

  @override
  String get feedbackUploadKeptBody => 'Your evidence is kept on this phone.';

  @override
  String get feedbackUploadOfflineBody =>
      'It will be sent when the connection is back.';

  @override
  String get feedbackEmptyFirst => 'No feedback.';

  @override
  String get feedbackEmptySecond => 'Yet.';

  @override
  String get feedbackQuestionType => 'Evidence type';

  @override
  String get feedbackQuestionFile => 'File';

  @override
  String get feedbackChooseFile => 'Choose file';

  @override
  String get feedbackRemoveFile => 'Remove';

  @override
  String get recapListHeadlineFirst => 'Your week.';

  @override
  String get recapListHeadlineSecond => 'It counts too.';

  @override
  String recapListWeekSubtitle(String start, String end) {
    return 'Week of $start to $end';
  }

  @override
  String recapListNewCommentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'new comments from your coach',
      one: 'new comment from your coach',
    );
    return '$_temp0';
  }

  @override
  String get recapListNotRated => 'Not rated';

  @override
  String get coachNameMoi => 'Moi';

  @override
  String get recapListEmptyHeadlineFirst => 'No recaps.';

  @override
  String get recapListEmptyHeadlineSecond => 'Yet.';

  @override
  String get recapListEmptyCoachText =>
      'Tell me how your week went in five steps.';

  @override
  String get recapListErrorHeadlineFirst => 'Something went wrong';

  @override
  String get recapListErrorHeadlineSecond => 'with the recap.';

  @override
  String recapStepKicker(int step, int total) {
    return 'Weekly recap · step $step of $total';
  }

  @override
  String get recapStepTrainingFirst => 'Training.';

  @override
  String get recapStepTrainingSecond => 'How it went.';

  @override
  String get recapStepNutritionFirst => 'Nutrition.';

  @override
  String get recapStepNutritionSecond => 'Your week counts.';

  @override
  String get recapStepRecoveryFirst => 'Recovery.';

  @override
  String get recapStepRecoverySecond => 'How you are.';

  @override
  String get recapStepGeneralFirst => 'General.';

  @override
  String get recapStepGeneralSecond => 'How you feel.';

  @override
  String get recapStepImprovementFirst => 'Improve.';

  @override
  String get recapStepImprovementSecond => 'Your opinion counts.';

  @override
  String get recapStepTrainingCoach =>
      'Tell me how your workouts went this week.';

  @override
  String get recapStepNutritionCoach => 'Tell me how you ate this week.';

  @override
  String get recapStepRecoveryCoach =>
      'Tell me how you rested and whether you felt any discomfort.';

  @override
  String get recapStepGeneralCoach => 'Tell me how you felt overall this week.';

  @override
  String get recapStepImprovementCoach =>
      'Tell me what you would improve about the service and the app.';

  @override
  String get recapStartHeadlineFirst => 'Your week.';

  @override
  String get recapStartHeadlineSecond => 'In five steps.';

  @override
  String get recapSaveDraft => 'Save draft';

  @override
  String get recapNextStep => 'Next';

  @override
  String recapZonesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count areas',
      one: '$count area',
    );
    return '$_temp0';
  }

  @override
  String recapZonesMore(int count) {
    return '+$count more';
  }

  @override
  String get recapZonesNone => 'No areas selected';

  @override
  String recapZonesSemantics(int count, String zones) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count areas',
      one: '$count area',
    );
    return '$_temp0: $zones';
  }

  @override
  String get recapImprovement => 'Improve';

  @override
  String get recapSentTitleFirst => 'Recap';

  @override
  String get recapSentTitleSecond => 'sent.';

  @override
  String get recapSentCoach =>
      'Thanks for telling me. I\'ll review it and leave my comment on your recap.';

  @override
  String get recapBackToRecaps => 'Back to recaps';

  @override
  String get recapSentClose => 'Close';

  @override
  String get trainingMilestoneTitle => 'Session done.';

  @override
  String trainingMilestoneName(String name) {
    return '$name.';
  }

  @override
  String get trainingMilestoneBackHome => 'Back to Home';

  @override
  String get exerciseSheetFeedbackHint => 'Optional · about this exercise';

  @override
  String exerciseSheetWatchVideo(String name) {
    return 'Watch the video of $name';
  }

  @override
  String exerciseSheetWeightUsed(String weight) {
    return 'Weight used: $weight';
  }
}
