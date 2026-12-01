// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get trainingDiscardPending => 'Descartar esta sesión pendiente';

  @override
  String trainingDiscardTitle(String day) {
    return '¿Descartar la sesión del $day?';
  }

  @override
  String trainingDiscardIdentity(String name, String date, String id) {
    return 'Entrenamiento: $name\nFecha: $date\nID de sesión: $id';
  }

  @override
  String get trainingDiscardExplanation =>
      'Esta sesión no tiene nada pendiente de enviar en este móvil. Se quitará de la lista.';

  @override
  String get trainingDiscardConfirm => 'Descartar y borrar';

  @override
  String get trainingDiscardSuccess => 'Sesión descartada.';

  @override
  String get trainingDiscardOwner =>
      'No se puede descartar: ha cambiado la cuenta o la sesión. Vuelve a abrir la lista con la cuenta correspondiente.';

  @override
  String get trainingDiscardIdentityChanged =>
      'No se puede descartar: esta sesión ya no está disponible o su identidad ha cambiado. Revisa la lista actualizada.';

  @override
  String get trainingDiscardUnknownOwner =>
      'No se puede descartar: no se puede verificar a quién pertenecen los datos locales.';

  @override
  String get trainingDiscardConfirmed =>
      'No se puede descartar: esta sesión ya está confirmada en el servidor.';

  @override
  String get trainingDiscardInFlight =>
      'Se está enviando algo de esta sesión. Espera a que termine e inténtalo de nuevo.';

  @override
  String get trainingDiscardDependencies =>
      'No se puede descartar: hay marcas de ese día sin sesión asociada o evidencias de otra sesión. Se conservan para no perder datos.';

  @override
  String get trainingDiscardConfirmEmpty => 'Descartar';

  @override
  String get trainingDiscardLead => 'Se borrarán de este móvil sin enviarse:';

  @override
  String get trainingDiscardWillDeleteMixed => 'Se borrarán de este móvil:';

  @override
  String trainingDiscardExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ejercicios',
      one: '1 ejercicio',
    );
    return '$_temp0';
  }

  @override
  String trainingDiscardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count series',
      one: '1 serie',
    );
    return '$_temp0';
  }

  @override
  String trainingDiscardEvidence(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count evidencias',
      one: '1 evidencia',
    );
    return '$_temp0';
  }

  @override
  String trainingDiscardEvidenceVideo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count evidencias en vídeo',
      one: '1 evidencia en vídeo',
    );
    return '$_temp0';
  }

  @override
  String trainingDiscardEvidencePhoto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos',
      one: '1 foto',
    );
    return '$_temp0';
  }

  @override
  String get trainingDiscardCompletion =>
      'El cierre pendiente de la sesión (RPE y nota)';

  @override
  String get trainingDiscardSentKept =>
      'Lo que ya se haya enviado se queda en tu historial.';

  @override
  String trainingDiscardPossiblySent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count envíos pueden haber llegado ya al servidor; si llegaron, se quedan en tu historial.',
      one:
          '1 envío puede haber llegado ya al servidor; si llegó, se queda en tu historial.',
    );
    return '$_temp0';
  }

  @override
  String get trainingDiscardIrreversible => 'No se puede deshacer.';

  @override
  String get trainingDiscardChanged =>
      'La sesión cambió mientras confirmabas. Revísala y vuelve a intentarlo.';

  @override
  String get trainingDiscardFailure =>
      'No se pudo guardar el descarte local. Los datos se conservan. Revisa el estado antes de intentarlo de nuevo.';

  @override
  String get weeklyHunger => 'Hambre semanal (opcional)';

  @override
  String get weeklyHungerScale =>
      '1 = nada de hambre · 10 = hambre extrema. Valora tu semana.';

  @override
  String get weeklyEnergy => 'Energía semanal (opcional)';

  @override
  String get weeklyEnergyScale =>
      '1 = sin energía · 10 = mucha energía. Valora tu semana.';

  @override
  String get weeklyDigestion => 'Digestión semanal (opcional)';

  @override
  String get weeklyDigestionScale =>
      '1 = muy mala, muchas molestias · 10 = muy buena, sin molestias.';

  @override
  String get weeklyStressScale =>
      '0 = sin estrés · 5 = estrés máximo. Escala histórica del recap.';

  @override
  String get optionalRatingNoData => 'Sin dato';

  @override
  String get appTagline => 'Tu entrenador personal, siempre contigo';

  @override
  String get loginHeadlineFirst => 'Tu plan.';

  @override
  String get loginHeadlineSecond => 'Siempre contigo.';

  @override
  String get loginSubtitle =>
      'Tu entrenador crea tu cuenta al empezar. Entra con el correo que le diste.';

  @override
  String get splashTagline => 'Entrena. Come. Evoluciona.';

  @override
  String get splashWelcomeFirst => 'Vamos a por';

  @override
  String get splashWelcomeSecond => 'tu cambio.';

  @override
  String get splashSlowStart => 'Conectando…';

  @override
  String get emailFieldLabel => 'Correo electrónico';

  @override
  String get emailValidationEmpty => 'Introduce tu correo electrónico';

  @override
  String get emailValidationInvalid => 'Correo electrónico no válido';

  @override
  String get passwordFieldLabel => 'Contraseña';

  @override
  String get passwordShowTooltip => 'Mostrar contraseña';

  @override
  String get passwordHideTooltip => 'Ocultar contraseña';

  @override
  String get passwordValidationEmpty => 'Introduce tu contraseña';

  @override
  String get passwordValidationLength =>
      'La contraseña debe tener al menos 8 caracteres';

  @override
  String get forgotPasswordButton => '¿Olvidaste tu contraseña?';

  @override
  String get emailFirstPrompt => 'Introduce tu email primero';

  @override
  String get passwordResetEmailSent =>
      'Email de recuperación enviado. Revisa tu bandeja de entrada.';

  @override
  String get passwordResetEmailFailed =>
      'No se pudo enviar el email. Verifica la dirección.';

  @override
  String get forgotPasswordTitle => 'Recupera tu contraseña';

  @override
  String get forgotHeadlineFirst => 'Recupera';

  @override
  String get forgotHeadlineSecond => 'tu contraseña.';

  @override
  String get forgotPasswordSubtitle =>
      'Introduce el correo asociado a tu cuenta y te enviaremos un enlace para restablecerla.';

  @override
  String get sendResetEmailButton => 'Enviar enlace';

  @override
  String get resetEmailSentTitle => 'Email enviado';

  @override
  String get resetEmailSentFirst => 'Email';

  @override
  String get resetEmailSentSecond => 'enviado.';

  @override
  String get resetEmailSentLinkTitle => 'Enlace enviado';

  @override
  String resetEmailSentSubtitle(Object email) {
    return 'Hemos enviado un enlace a $email. Revisa tu bandeja de entrada y la carpeta de correo no deseado.';
  }

  @override
  String get loginButton => 'Iniciar sesión';

  @override
  String get continueWithDivider => 'o continúa con';

  @override
  String get continueWithGoogle => 'Continuar con Google';

  @override
  String get continueWithApple => 'Continuar con Apple';

  @override
  String get linkSocialTitle => 'Vincular acceso';

  @override
  String linkSocialDescription(Object email, Object provider) {
    return 'Ya existe una cuenta EXOM para $email. Introduce tu contraseña actual para vincular este acceso.';
  }

  @override
  String get linkSocialConfirmButton => 'Vincular';

  @override
  String get accountLockedTitle => 'Cuenta bloqueada';

  @override
  String get accountLockedMessage =>
      'Tu cuenta ha sido bloqueada temporalmente.';

  @override
  String get accountLockedHeadlineFirst => 'Cuenta';

  @override
  String get accountLockedHeadlineSecond => 'bloqueada.';

  @override
  String get accountLockedCoachAuthor => 'Tu entrenador';

  @override
  String get accountLockedCoachMessage =>
      'Contacta conmigo para más información.';

  @override
  String get backToLoginButton => 'Volver al inicio de sesión';

  @override
  String get welcomeOnboarding => '¡Bienvenido\na EXOM!';

  @override
  String get onboardingStepsMessage =>
      'Sigue estos pasos para comenzar tu experiencia.';

  @override
  String get completeProfileTitle => 'Completa tu perfil';

  @override
  String get completeProfileSubtitle =>
      'Añade tus datos para que el entrenador pueda personalizarte el plan.';

  @override
  String get waitForCoachTitle => 'Espera a tu entrenador';

  @override
  String get waitForCoachSubtitle =>
      'Te asignaremos un entrenador personal que diseñará tu rutina.';

  @override
  String get startTransformationTitle => 'Empieza tu transformación';

  @override
  String get startTransformationSubtitle =>
      'Sigue tu plan, registra tu progreso y alcanza tus objetivos.';

  @override
  String get completeProfileButton => 'Completar perfil';

  @override
  String get doItLaterButton => 'Hacerlo más tarde';

  @override
  String pageNotFoundError(String error) {
    return 'Página no encontrada: $error';
  }

  @override
  String get userDefaultName => 'Usuario';

  @override
  String get exomMemberLabel => 'Miembro EXOM';

  @override
  String get profileMenuItem => 'Perfil';

  @override
  String get challengesMenuItem => 'Retos';

  @override
  String get weeklyRecapMenuItem => 'Recap semanal';

  @override
  String get feedbackMenuItem => 'Feedback';

  @override
  String get settingsMenuItem => 'Ajustes';

  @override
  String get helpMenuItem => 'Ayuda';

  @override
  String get logOutMenuItem => 'Cerrar sesión';

  @override
  String get restDayTitle => 'Día de descanso';

  @override
  String get restDayMessage =>
      'No tienes entrenamiento asignado para hoy.\nAprovecha para recuperarte.';

  @override
  String get openCalendarButton => 'Ver calendario';

  @override
  String get todaysTrainingTitle => 'Entrenamiento de hoy';

  @override
  String get todaysTrainingsTitle => 'Entrenamientos de hoy';

  @override
  String assignedTrainingsCount(int count) {
    return '$count entrenamientos asignados';
  }

  @override
  String get trainingUntitledLabel => 'Sin nombre';

  @override
  String get trainingCompletedLabel => 'Completado';

  @override
  String get viewTrainingButton => 'Ver entrenamiento';

  @override
  String get continueTrainingButton => 'Continuar';

  @override
  String get startTrainingButton => 'Comenzar';

  @override
  String get trainingStrength => 'Fuerza';

  @override
  String get trainingMobility => 'Flexibilidad';

  @override
  String get todaysDietTitle => 'Dieta de hoy';

  @override
  String get nutritionPlanDefault => 'Plan nutricional';

  @override
  String get nextMealLabel => 'Siguiente';

  @override
  String get nextMealButton => 'Siguiente comida';

  @override
  String get viewFullDietButton => 'Ver dieta completa';

  @override
  String get todayLabel => 'Hoy';

  @override
  String get tomorrowLabel => 'Mañana';

  @override
  String get dayAfterTomorrowLabel => 'Pasado mañana';

  @override
  String get yesterdayLabel => 'Ayer';

  @override
  String get twoDaysAgoLabel => 'Antes de ayer';

  @override
  String inDaysLabel(int diff) {
    return 'En $diff días';
  }

  @override
  String daysAgoLabel(int diff) {
    return 'Hace $diff días';
  }

  @override
  String get keepItUpSubtitle => '¡Sigue así!';

  @override
  String get sleepQualityGood => 'Calidad buena';

  @override
  String get sleepQualityFair => 'Calidad media';

  @override
  String get sleepQualityLow => 'Poco sueño';

  @override
  String get allTrainingsSection => 'Todos los entrenamientos';

  @override
  String get noTrainingsAvailable => 'No hay entrenamientos disponibles';

  @override
  String get askCoachForPlan =>
      'Contacta a tu entrenador para que te asigne un plan';

  @override
  String get noTrainingAssignedToday => 'No hay entrenamiento asignado hoy';

  @override
  String get noTrainingAssignedForDate =>
      'No hay entrenamiento asignado para esa fecha';

  @override
  String get enjoyRestDay => 'Disfruta tu día de descanso';

  @override
  String get noDietTodayMessage => 'No tienes dieta asignada hoy';

  @override
  String get noDietForDateMessage => 'No tienes dieta asignada para esa fecha';

  @override
  String get contactCoachForPlanMessage =>
      'Contacta a tu entrenador para que te asigne un plan nutricional';

  @override
  String get contactCoachButton => 'Contactar entrenador';

  @override
  String get mealsOfTheDayLabel => 'Comidas del día';

  @override
  String dietMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comidas',
      one: '$count comida',
    );
    return '$_temp0';
  }

  @override
  String get todaysPlanLabel => 'Plan de hoy';

  @override
  String get planForLabel => 'Plan de';

  @override
  String dietMealsProgress(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      completed,
      locale: localeName,
      other: 'completadas',
      one: 'completada',
    );
    return '$completed/$total $_temp0';
  }

  @override
  String get completedFeminine => 'Completada';

  @override
  String get openPlan => 'Ver plan';

  @override
  String get mealTypeBreakfast => 'Desayuno';

  @override
  String get mealTypeLunch => 'Almuerzo';

  @override
  String get mealTypeSnack => 'Snack';

  @override
  String get mealTypeDinner => 'Cena';

  @override
  String get richInLabel => 'Rico en';

  @override
  String get openRecipeButton => 'Ver receta en Google';

  @override
  String get recipeButton => 'Receta';

  @override
  String get mealCompletedButton => 'Completada';

  @override
  String get completeButton => 'Completar';

  @override
  String get markMealCompletedButton => 'Marcar como completada';

  @override
  String mealMarkCompleteLabel(String meal) {
    return 'Marcar $meal como completada';
  }

  @override
  String mealMarkUncompleteLabel(String meal) {
    return 'Desmarcar $meal como completada';
  }

  @override
  String get markExerciseCompletedButton => 'Marcar como completado';

  @override
  String get exerciseCompletedButton => 'Ejercicio completado';

  @override
  String get nutritionalInfoTitle => 'Información nutricional';

  @override
  String get caloriesLabel => 'Calorías';

  @override
  String get remainingToConsumeLabel => 'Por consumir';

  @override
  String get remainingKcalLabel => 'kcal restantes';

  @override
  String remainingTrainingMinutes(int minutes) {
    return '≈ $minutes min restantes';
  }

  @override
  String remainingTrainingWork(int exercises, int sets) {
    return '$exercises ejercicios · $sets series restantes';
  }

  @override
  String get proteinLabel => 'Proteína';

  @override
  String get carbsLabel => 'Carbos';

  @override
  String get fatsLabel => 'Grasas';

  @override
  String get ingredientsTitle => 'Ingredientes';

  @override
  String get calendarLoadError => 'Error al cargar el calendario';

  @override
  String get trainingsCompletedThisWeek => 'entrenos completados esta semana';

  @override
  String get mealsCompletedThisWeek => 'comidas completadas esta semana';

  @override
  String get noActivityAssigned => 'Sin actividad asignada';

  @override
  String get openDetail => 'Ver detalle';

  @override
  String get goToMonthButton => 'Ir al mes';

  @override
  String get warmUp => 'Calentamiento';

  @override
  String get cooldown => 'Enfriamiento';

  @override
  String get addQuickNoteOptional => 'Añadir nota rápida (Opcional)';

  @override
  String get yourTrainingNote => 'Tu nota';

  @override
  String get historicalDayNoteUnattributed =>
      'Nota histórica del día · Ejecución no identificada';

  @override
  String get trainerReply => 'Respuesta de tu entrenador';

  @override
  String get completedExercisesLabel => 'ejercicios completados';

  @override
  String get workoutCompletedMessage => '¡Entrenamiento completado!';

  @override
  String get rest => 'descanso';

  @override
  String get sets => 'Series';

  @override
  String get repsOrTime => 'Reps/Dur.';

  @override
  String get restLabel => 'Descanso';

  @override
  String exerciseMetadata(int sets, String reps, int rest) {
    String _temp0 = intl.Intl.pluralLogic(
      sets,
      locale: localeName,
      other: '$sets series',
      one: '1 serie',
    );
    return '$_temp0 x $reps · Descanso ${rest}s';
  }

  @override
  String get description => 'Descripción';

  @override
  String get explanation => 'Explicación';

  @override
  String get technique => 'Técnica';

  @override
  String get commonMistakes => 'Errores comunes';

  @override
  String get feedbackSentSuccessfully => 'Feedback enviado correctamente';

  @override
  String get noFeedbackYet => 'Aún no has enviado ningún feedback';

  @override
  String get sendFeedback => 'Enviar feedback';

  @override
  String get fileUrlImageOrVideo => 'URL del archivo (imagen o vídeo)';

  @override
  String get urlIsRequired => 'La URL es obligatoria';

  @override
  String get additionalNotesOptional => 'Notas adicionales (opcional)';

  @override
  String get challengesTitle => 'Mis Retos';

  @override
  String get challengesStreakHeadlineFirst => 'Días';

  @override
  String get challengesStreakHeadlineSecond => 'seguidos.';

  @override
  String challengesStreakEarlierDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count días anteriores',
      one: '+$count día anterior',
    );
    return '$_temp0';
  }

  @override
  String get challengesWeekHeadlineFirst => 'Tu semana.';

  @override
  String get challengesWeekHeadlineSecond => 'También cuenta.';

  @override
  String get challengesLoadError => 'Error al cargar los retos';

  @override
  String get mainGoalSection => 'Objetivo principal';

  @override
  String get weeklyChallengesSection => 'Retos semanales';

  @override
  String get unlockedAchievementsSection => 'Logros desbloqueados';

  @override
  String get viewAllButton => 'Ver todos';

  @override
  String get achievementLocked => 'Bloqueado';

  @override
  String get achievementBoardTitle => 'Todos los logros';

  @override
  String get noActiveChallenges => 'Sin retos activos';

  @override
  String get noActiveChallengesMessage =>
      'Tu entrenador aún no te ha asignado retos. Empieza completando tus entrenamientos y comidas para desbloquear retos automáticos.';

  @override
  String get lockedAchievementsHint =>
      'Completa retos para desbloquear medallas';

  @override
  String get noUnlockedAchievementsTitle =>
      'Aún no tienes logros desbloqueados';

  @override
  String get noUnlockedAchievementsMessage =>
      'Completa retos para desbloquear medallas. Puedes ver todos los logros disponibles.';

  @override
  String get pendingChallengeLabel => 'Reto pendiente';

  @override
  String get challengeDeadlineLabel => 'Fecha límite';

  @override
  String get challengeUntilLabel => 'Hasta';

  @override
  String get helpCenter => 'Centro de ayuda';

  @override
  String get helpCenterDescription =>
      'Todo lo importante para usar EXOM en tu día a día: métricas, entrenamientos, dieta, modo sin conexión y vías de contacto.';

  @override
  String get sendQuestionOrIssue => 'Enviar duda o incidencia';

  @override
  String get notificationsAndCache => 'Notificaciones y caché';

  @override
  String get supportAndLinks => 'Soporte y enlaces';

  @override
  String get supportCenter => 'Centro de soporte';

  @override
  String get supportCenterDescription =>
      'Abre la página externa de soporte y contacto de EXOM.';

  @override
  String get couldNotOpenSupportPage =>
      'No se pudo abrir la página de soporte.';

  @override
  String get emailSupportDescription =>
      'Abre tu cliente de correo con un email a soporte@exom.app.';

  @override
  String get couldNotOpenMailApp => 'No se pudo abrir la aplicación de correo.';

  @override
  String get frequentlyAskedQuestions => 'Preguntas frecuentes';

  @override
  String get helpHeadlineFirst => 'Tus dudas.';

  @override
  String get helpHeadlineSecond => 'Con tu entrenador.';

  @override
  String get helpCoachAuthor => 'Tu entrenador';

  @override
  String get helpCoachText => 'Si no encuentras la respuesta, escríbeme.';

  @override
  String get helpOpensInBrowser => 'Se abre en el navegador';

  @override
  String get helpOpensInMail => 'Se abre en tu aplicación de correo';

  @override
  String get creditsDescription =>
      'Producto EXOM de valor añadido para clientes. Desarrollo principal por Carlos Sánchez Román, con aplicación móvil en Flutter y servidor en NestJS.';

  @override
  String get developer => 'Desarrollador';

  @override
  String get couldNotOpenGithubProfile =>
      'No se pudo abrir el perfil de GitHub.';

  @override
  String get registerWeightMuscleAndMeasurements =>
      '¿Cómo registro mi peso, masa muscular y medidas?';

  @override
  String get registerWeightExplanation =>
      'Ve a tu perfil y entra en \"Mis métricas\". Desde ahí puedes guardar peso, masa muscular, horas de sueño y medidas corporales. Si no tienes una medición directa de masa muscular, puedes usar la calculadora SEEN con edad, altura, sexo y pantorrilla para obtener una estimación.';

  @override
  String get markWorkoutCompleted =>
      '¿Cómo marco un entrenamiento como completado?';

  @override
  String get markWorkoutExplanation =>
      'Entra en el entrenamiento del día desde Inicio o desde Entrenamientos. Puedes marcar ejercicios uno a uno o completar la sesión completa desde el resumen final.';

  @override
  String get markMealCompleted => '¿Cómo marco una comida como completada?';

  @override
  String get markMealExplanation =>
      'Abre la dieta del día, entra en la comida correspondiente y pulsa el botón de completado. Inicio y Calendario reflejarán el avance real del día.';

  @override
  String get useAppOffline => '¿Puedo usar la app sin conexión?';

  @override
  String get useAppOfflineExplanation =>
      'Sí. La app conserva en caché los últimos datos cargados de Inicio, Perfil, Calendario, Dieta, Entreno y Métricas. Sin conexión puedes consultarlos, aunque no se enviarán cambios al servidor.';

  @override
  String get weeklyRecapPurpose => '¿Para qué sirve el ReCap semanal?';

  @override
  String get weeklyRecapExplanation =>
      'El ReCap te permite resumir tu semana para que tu entrenador entienda cómo has rendido, comido, descansado y qué sensaciones has tenido.';

  @override
  String get contactCoachReportProblem =>
      '¿Cómo contacto con mi entrenador o reporto un problema?';

  @override
  String get contactCoachExplanation =>
      'Usa la sección Feedback para enviar dudas, incidencias o material técnico. Es el canal principal dentro de la app para que tu entrenador o el equipo de soporte puedan darte seguimiento.';

  @override
  String get profilePageTitle => 'Perfil';

  @override
  String get profileFallbackUserName => 'USUARIO EXOM';

  @override
  String get beginnerLevel => 'Principiante';

  @override
  String get intermediateLevel => 'Intermedio';

  @override
  String get advancedLevel => 'Avanzado';

  @override
  String get loseWeightGoal => 'Perder peso';

  @override
  String get gainMuscleGoal => 'Ganar músculo';

  @override
  String get maintainGoal => 'Mantener';

  @override
  String get improveFitnessGoal => 'Mejorar la condición física';

  @override
  String get updateWeightButton => 'Actualizar peso';

  @override
  String get updateMeasurementsButton => 'Actualizar medidas';

  @override
  String get weeklyRecapButton => 'ReCap semanal';

  @override
  String get weightProgressTitle => 'Progreso del peso';

  @override
  String get noDataYetMessage => 'Sin datos todavía';

  @override
  String get logMetricsPrompt =>
      'Registra tu peso y medidas para empezar\na ver tu evolución.';

  @override
  String get logMetricsButton => 'Registrar métricas';

  @override
  String get muscleMassGoalTitle => 'Objetivo de masa muscular';

  @override
  String get muscleMassLabel => 'Masa muscular';

  @override
  String get goalLabel => 'Objetivo';

  @override
  String get setYourGoal => 'Define tu objetivo';

  @override
  String get latestMeasurementLabel => 'Última medición';

  @override
  String get updateYourMetrics => 'Actualiza tus métricas';

  @override
  String get currentCaption => 'actual';

  @override
  String get muscleGoalEmptyState =>
      'Registra una medición directa o usa la estimación SEEN desde métricas para ver la evolución.';

  @override
  String get logOrCalculateButton => 'Registrar o calcular';

  @override
  String get ofGoalPercentage => 'del objetivo';

  @override
  String get daysWithinGoal => 'días dentro del objetivo';

  @override
  String get todayCaption => 'hoy';

  @override
  String get bodyDataTitle => 'Datos corporales';

  @override
  String get lastUpdatedLabel => 'Última actualización';

  @override
  String get syncedWithProfileAndMetrics =>
      'Sincronizada con perfil y métricas';

  @override
  String get addHeightInMetrics =>
      'Añádela en métricas para mejorar el seguimiento';

  @override
  String get measurementsLabel => 'Medidas';

  @override
  String get noDataLabel => 'Sin datos';

  @override
  String get updateMetricsButton => 'Actualizar métricas';

  @override
  String get validHeightRequired =>
      'Introduce una altura válida antes de guardar.';

  @override
  String get validWeightRequired =>
      'Introduce un peso válido antes de guardar.';

  @override
  String get validSleepRequired =>
      'Introduce las horas de sueño en formato numérico antes de guardar.';

  @override
  String get validMuscleMassRequired =>
      'Introduce una masa muscular válida antes de guardar.';

  @override
  String measurementReviewTemplate(String measurement) {
    return 'Revisa la medida de $measurement antes de guardar.';
  }

  @override
  String get noChangesMessage =>
      'No has modificado ninguna métrica para guardar.';

  @override
  String get metricsPageTitle => 'Actualizar métricas';

  @override
  String get metricsFormSubtitle =>
      'Peso, altura, masa muscular, sueño y medidas';

  @override
  String metricsWeightDecrease(String step) {
    return 'Restar $step';
  }

  @override
  String metricsWeightIncrease(String step) {
    return 'Sumar $step';
  }

  @override
  String get recordDateTitle => 'Fecha del registro';

  @override
  String get recordDateDescription =>
      'El registro se guardará para la fecha seleccionada. Así puedes apuntar métricas y sueño de días anteriores.';

  @override
  String get heightSectionTitle => 'Altura';

  @override
  String get heightDescription =>
      'La altura se guarda en tu histórico de métricas y también actualiza tu perfil para mantener coherencia con el cálculo SEEN.';

  @override
  String get weightSectionTitle => 'Peso';

  @override
  String get manualEntryToggle => 'Entrada manual';

  @override
  String get metricsWeightTypeHint => 'Toca la cifra para escribirla.';

  @override
  String get weightUpdateNote =>
      'El peso solo se guarda si lo modificas en esta actualización.';

  @override
  String get weightUpdateNoteToday =>
      'Hoy se guardará el peso de tu perfil aunque no lo cambies.';

  @override
  String get muscleMassSectionTitle => 'Masa muscular';

  @override
  String get muscleMassDescription =>
      'Registra tu estimación actual para comparar tu evolución con el objetivo del perfil.';

  @override
  String get seenCalculatorTitle => 'Calculadora SEEN';

  @override
  String get seenCalculatorDescription =>
      'Si no tienes una medición directa, puedes usar una estimación basada en edad, altura, sexo y circunferencia de pantorrilla. Fuente: calculadora SEEN, basada en Santos et al., JPEN 2019.';

  @override
  String get seenSourceLink =>
      'Fuente: calculadora SEEN y artículo de referencia';

  @override
  String get calculateEstimateButton => 'Calcular estimación';

  @override
  String get sleepHoursSectionTitle => 'Horas de sueño';

  @override
  String get sleepHoursDescription =>
      'Indica cuántas horas dormiste en la noche correspondiente a esta fecha.';

  @override
  String get sleepVeryLow => 'Muy poco sueño';

  @override
  String get sleepInsufficient => 'Sueño insuficiente';

  @override
  String get sleepOptimal => 'Sueño óptimo';

  @override
  String get sleepTooMuch => 'Demasiado sueño';

  @override
  String get bodyMeasurementsTitle => 'Medidas corporales';

  @override
  String get listViewToggle => 'Lista';

  @override
  String get bodyViewToggle => 'Cuerpo';

  @override
  String get frontViewLabel => 'Frontal';

  @override
  String get backViewLabel => 'Posterior';

  @override
  String get saveMetricsButton => 'Guardar métricas';

  @override
  String get quickSeenEstimate => 'Estimación rápida SEEN';

  @override
  String get seenFormulaDescription =>
      'Usa la fórmula de la SEEN para estimar masa muscular esquelética apendicular a partir de edad, altura, sexo y pantorrilla. Fuente: Santos et al., JPEN 2019, referenciado por SEEN.';

  @override
  String get ageLabel => 'Edad';

  @override
  String get yearsLabel => 'años';

  @override
  String get calfLabel => 'Pantorrilla';

  @override
  String get sexLabel => 'Sexo';

  @override
  String get maleOption => 'Hombre';

  @override
  String get femaleOption => 'Mujer';

  @override
  String get invalidAgeError => 'Introduce una edad válida.';

  @override
  String get invalidHeightError => 'Introduce una altura válida.';

  @override
  String get invalidCalfError =>
      'Introduce una circunferencia de pantorrilla válida.';

  @override
  String get selectSexError =>
      'Selecciona un sexo para aplicar la fórmula SEEN.';

  @override
  String get estimationFailedError =>
      'No se ha podido calcular una estimación válida con esos datos.';

  @override
  String get calculateAndUseButton => 'Calcular y usar';

  @override
  String get metricsSuccessMessage => 'Métricas guardadas correctamente';

  @override
  String seenEstimateApplied(String estimate, String asmi) {
    return 'Estimación SEEN aplicada: $estimate (ASMI $asmi kg/m²)';
  }

  @override
  String get recapStartTitle => 'Formulario ReCap semanal';

  @override
  String get recapStartDescription =>
      'Completa los cinco pasos para que tu entrenador entienda cómo ha ido tu semana y pueda ajustar el plan.';

  @override
  String get recapStartButton => 'Comenzar';

  @override
  String get recapSendFormButton => 'Enviar formulario';

  @override
  String get recapReviewAndSendButton => 'Revisar y enviar';

  @override
  String get recapImprovementTitle => 'Ayúdanos a mejorar';

  @override
  String get recapImprovementRatingsTitle => 'Valoraciones';

  @override
  String get recapImprovementRatingsSubtitle =>
      'Tu opinión nos ayuda a mejorar la experiencia y el acompañamiento.';

  @override
  String get recapWhatCanWeImprove => '¿Qué podemos mejorar?';

  @override
  String get recapTellUsMore => 'Cuéntanos más';

  @override
  String get newRecap => 'Nuevo recap';

  @override
  String get editRecap => 'Editar recap';

  @override
  String get weeklyRecapTitle => 'Recap semanal';

  @override
  String get recapTraining => 'Entreno';

  @override
  String get recapNutrition => 'Nutrición';

  @override
  String get recapRecovery => 'Recuperación';

  @override
  String get recapGeneral => 'General';

  @override
  String get couldNotLoadRecap => 'No se pudo cargar el recap';

  @override
  String get weekWithoutDates => 'Semana sin fechas';

  @override
  String get notRatedFeminine => 'No valorada';

  @override
  String get notRated => 'No valorado';

  @override
  String get noZonesSelected => 'Sin zonas marcadas';

  @override
  String get noAreasSelected => 'Sin áreas seleccionadas';

  @override
  String get youHaveNotSentAnyRecapYet => 'Todavía no has enviado ningún recap';

  @override
  String get useThisSpaceToSummarizeYourWeek =>
      'Usa este espacio para resumir tu semana y dar contexto útil a tu entrenador.';

  @override
  String get createMyFirstRecap => 'Crear mi primer recap';

  @override
  String get yourWeeklyHistory => 'Tu histórico semanal';

  @override
  String get trackYourWeeksReviewPreviousRecaps =>
      'Mantén trazabilidad de tus semanas, revisa recaps anteriores y continúa borradores pendientes.';

  @override
  String get viewSummary => 'Ver resumen';

  @override
  String get trainingNotRated => 'Entreno sin valorar';

  @override
  String get nutritionNotRated => 'Nutrición sin valorar';

  @override
  String get moodNotRated => 'Ánimo sin valorar';

  @override
  String get completeTheFourBlocksAndSendYourWeeklySummary =>
      'Completa los cinco pasos y envía tu resumen semanal.';

  @override
  String get sendRecap => 'Enviar recap';

  @override
  String get continueToNextStep => 'Continuar al siguiente paso';

  @override
  String get generalState => 'Estado general';

  @override
  String get yourMentalAndEmotionalContextAlsoMatters =>
      'Tu contexto mental y emocional también cuenta.';

  @override
  String get mainMood => 'Ánimo predominante';

  @override
  String get howYouFeltMostOfTheWeek =>
      'Cómo te has sentido la mayor parte de la semana.';

  @override
  String get rateStressLevel => 'Valorar nivel de estrés';

  @override
  String get enableItIfYouWantToReportThePressureOrLoadOfTheWeek =>
      'Actívalo si quieres reportar la presión o carga de la semana.';

  @override
  String get perceivedStress => 'Estrés percibido';

  @override
  String get howMuchStressDidYouFeelThisWeek =>
      '¿Cuánto estrés has sentido esta semana?';

  @override
  String get serviceFeedback => 'Feedback sobre el servicio';

  @override
  String get helpImproveTheExperienceAndSupport =>
      'Ayuda a mejorar la experiencia y el acompañamiento.';

  @override
  String get rateTheApp => 'Valora la app';

  @override
  String get yourOverallExperienceWithTheApp =>
      'Tu experiencia general con la aplicación.';

  @override
  String get rateTheService => 'Valora el servicio';

  @override
  String get howYouRateTheSupportReceivedThisWeek =>
      'Cómo percibes el soporte recibido esta semana.';

  @override
  String get selectThePointsWhereYouWantMoreSupport =>
      'Selecciona los puntos donde quieres más apoyo.';

  @override
  String get finalComments => 'Comentarios finales';

  @override
  String get closeTheWeekWithWhatMattersForYourCoach =>
      'Cierra la semana con lo más relevante para tu entrenador.';

  @override
  String get shareAnyRelevantDetailFromYourWeek =>
      'Comparte cualquier detalle relevante de tu semana.';

  @override
  String get suggestionsOrImprovements => 'Sugerencias o mejoras';

  @override
  String get egIWouldLikeMoreContextInTheSessions =>
      'Ej: me gustaría más contexto en las sesiones o una mejor guía para el fin de semana.';

  @override
  String get loadAndFeelings => 'Carga y sensaciones';

  @override
  String get tellUsHowYouFeltTrainingThisWeek =>
      'Cuéntanos cómo te has sentido entrenando esta semana.';

  @override
  String get overallEffort => 'Esfuerzo general';

  @override
  String get howDidYouFeelWithTheTrainingLoad =>
      '¿Cómo te has sentido con la carga de entrenos?';

  @override
  String get completedSessions => 'Sesiones completadas';

  @override
  String get howDoYouRateTheNumberOfSessions =>
      '¿Cómo valoras el número de sesiones?';

  @override
  String get dailyActivity => 'Actividad diaria';

  @override
  String get dailyActivityRecapDescription =>
      'Añade el movimiento cotidiano para completar el contexto de la semana.';

  @override
  String get averageDailySteps => 'Media diaria de pasos';

  @override
  String get averageDailyStepsHelper =>
      'Consulta la media de los últimos siete días en tu móvil o reloj.';

  @override
  String get averageDailyStepsHint => 'Ej: 8500';

  @override
  String get stepsPerDay => 'pasos/día';

  @override
  String get averageDailyStepsRangeError =>
      'Introduce un valor entre 0 y 200.000.';

  @override
  String get correctInvalidRecapFields =>
      'Corrige los campos no válidos antes de guardar o enviar.';

  @override
  String get perceivedProgress => 'Progreso percibido';

  @override
  String get chooseTheProgressThatBestReflectsYourWeek =>
      'Selecciona la evolución que mejor refleje tu semana.';

  @override
  String get progressPerception => 'Percepción de progreso';

  @override
  String get yourOverallFeelingAboutThePlanProgress =>
      'Tu sensación general sobre la evolución del plan.';

  @override
  String get trainingNotes => 'Notas de entreno';

  @override
  String get addContextSoYourCoachCanReviewYourWeekBetter =>
      'Añade contexto para que el entrenador revise mejor tu semana.';

  @override
  String get recapTrainingObservations => 'Observaciones';

  @override
  String get egItWasHardToKeepThePaceOnThursday =>
      'Ej: me costó mantener el ritmo el jueves o noté mejor técnica en sentadilla.';

  @override
  String get weekQuality => 'Calidad de la semana';

  @override
  String get rateHowYourNutritionWentTheseDays =>
      'Valora cómo ha ido tu alimentación estos días.';

  @override
  String get nutritionQuality => 'Calidad nutricional';

  @override
  String get yourOverallPerceptionOfThisWeeksNutrition =>
      'Tu percepción general sobre la alimentación semanal.';

  @override
  String get mealQuality => 'Calidad de comidas';

  @override
  String get howDoYouRateYourNutritionThisWeek =>
      '¿Cómo valoras tu alimentación esta semana?';

  @override
  String get tellUsIfYouPaidAttentionToThisArea =>
      'Indica si has prestado atención a este aspecto.';

  @override
  String get iWantToRateMyHydration => 'Quiero valorar mi hidratación';

  @override
  String get enableItIfYouWantToReportHowItWentDuringTheWeek =>
      'Actívalo si quieres reportar cómo fue durante la semana.';

  @override
  String get hydrationLevel => 'Nivel de hidratación';

  @override
  String get chooseTheOptionThatFitsYouBest =>
      'Selecciona la opción que mejor encaje contigo.';

  @override
  String get nutritionNotes => 'Notas de alimentación';

  @override
  String get addContextForIssuesCravingsOrDifficulties =>
      'Deja contexto para incidencias, antojos o dificultades.';

  @override
  String get egItWasHardToOrganizeBreakfasts =>
      'Ej: me costó organizar desayunos o he mantenido mejor la estructura los fines de semana.';

  @override
  String get restAndRecovery => 'Descanso y recuperación';

  @override
  String get rateHowYourBodyRespondedThisWeek =>
      'Evalúa cómo ha respondido tu cuerpo esta semana.';

  @override
  String get selectTheRangeThatRepeatedTheMost =>
      'Selecciona el rango que más se repitió.';

  @override
  String get fatigueLevel => 'Nivel de fatiga';

  @override
  String get howYourOverallEnergyFelt => 'Cómo te sentiste en energía general.';

  @override
  String get discomfortOrTightness => 'Molestias o cargas';

  @override
  String get tapTheAreasThatFeltTheMostLoaded =>
      'Toca las zonas que has sentido más cargadas.';

  @override
  String get areasWithPainOrTension => 'Zonas con dolor o tensión';

  @override
  String get tapTheAffectedBodyAreas =>
      'Pulsa sobre las zonas del cuerpo afectadas.';

  @override
  String get painIntensity => 'Intensidad del dolor';

  @override
  String get overallLevelOfDiscomfortFelt =>
      'Nivel general de las molestias percibidas.';

  @override
  String get recoveryNotes => 'Notas de recuperación';

  @override
  String get addAnythingImportantToAdjustThePlan =>
      'Añade lo que creas importante para ajustar el plan.';

  @override
  String get egIStillHaveLowerBackTightness =>
      'Ej: arrastro tensión lumbar o he dormido mejor desde que bajó el volumen de carga.';

  @override
  String get appearanceSettingsTitle => 'Apariencia';

  @override
  String get systemThemeOption => 'Sistema';

  @override
  String get systemThemeDescription =>
      'Sigue automáticamente el modo configurado en tu dispositivo';

  @override
  String get lightThemeOption => 'Claro';

  @override
  String get lightThemeDescription =>
      'Activa una versión luminosa y cálida alineada con la paleta del producto';

  @override
  String get darkThemeOption => 'Oscuro';

  @override
  String get darkThemeDescription =>
      'Mantiene la experiencia nocturna actual para reducir brillo y fatiga visual';

  @override
  String get accountSettingsTitle => 'Cuenta';

  @override
  String get editProfileOption => 'Editar perfil';

  @override
  String get editProfileDescription =>
      'Foto, objetivo y datos visibles en tu ficha';

  @override
  String get myMetricsOption => 'Mis métricas';

  @override
  String get myMetricsDescription =>
      'Peso, masa muscular, sueño y medidas corporales';

  @override
  String get unitsSettingsTitle => 'Unidades';

  @override
  String get metricOption => 'Métrico';

  @override
  String get metricDescription => 'Usa kilos y centímetros en toda la app';

  @override
  String get imperialDescription =>
      'Usa libras y pulgadas, guardando en métrico internamente';

  @override
  String get languageSettingsTitle => 'Idioma';

  @override
  String get systemLanguageOption => 'Sistema';

  @override
  String get systemLanguageDescription =>
      'Usa automáticamente el idioma configurado en tu dispositivo';

  @override
  String get spanishLanguageDescription => 'Interfaz principal en español.';

  @override
  String get englishLanguageDescription => 'Interfaz principal en inglés.';

  @override
  String get privacySettingsTitle => 'Privacidad';

  @override
  String get privacyPolicyOption => 'Política de privacidad';

  @override
  String get privacyPolicyDescription =>
      'Abre la política externa para revisar tratamiento de datos y privacidad.';

  @override
  String get supportContactOption => 'Soporte y contacto';

  @override
  String get supportContactDescription => 'Abre la página de soporte de EXOM.';

  @override
  String get emailSupportOption => 'Escribir a soporte';

  @override
  String get emailSupportOptionDescription =>
      'Prepara un email externo para soporte.';

  @override
  String get serviceSupportEmailOption => 'Dudas del servicio';

  @override
  String get serviceSupportEmailDescription =>
      'Escribe a exom.method@gmail.com para altas, acceso y dudas de EXOM Method.';

  @override
  String get technicalSupportEmailOption => 'Dudas técnicas';

  @override
  String get technicalSupportEmailDescription =>
      'Escribe a csroman.dev@gmail.com para errores de app, instalación o incidencias técnicas.';

  @override
  String get notificationsSettingsTitle => 'Notificaciones';

  @override
  String get pushNotificationsOption => 'Notificaciones push';

  @override
  String get pushNotificationsDescription =>
      'Avisos de entrenador, seguimiento y recordatorios';

  @override
  String get restTimerSoundOption => 'Sonido al finalizar el descanso';

  @override
  String get restTimerSoundDescription =>
      'Reproduce un aviso al terminar el temporizador';

  @override
  String get dataAndSupportTitle => 'Datos y soporte';

  @override
  String get offlineModeOption => 'Modo sin conexión';

  @override
  String get offlineModeDescription =>
      'La app conserva los últimos datos cargados de Inicio, Perfil, Calendario, Dieta y Entreno';

  @override
  String get clearCacheOption => 'Borrar caché local';

  @override
  String get clearCacheDescription =>
      'Elimina los datos sin conexión guardados en este dispositivo';

  @override
  String get sendFeedbackOption => 'Enviar feedback';

  @override
  String get sendFeedbackDescription =>
      'Comparte dudas, incidencias o feedback técnico';

  @override
  String get helpAndFaqOption => 'Ayuda y preguntas frecuentes';

  @override
  String get helpAndFaqDescription =>
      'Preguntas frecuentes, uso sin conexión y soporte';

  @override
  String get applicationSettingsTitle => 'Aplicación';

  @override
  String get versionOption => 'Versión';

  @override
  String get versionDescription => 'Compilación actual del cliente móvil';

  @override
  String get recommendedUpdateTitle => 'Nueva versión disponible';

  @override
  String get recommendedUpdateMessage =>
      'Hay una actualización recomendada de EXOM. Puedes seguir usando la app, pero te recomendamos instalar la última versión.';

  @override
  String get requiredUpdateTitle => 'Actualización necesaria';

  @override
  String get requiredUpdateMessage =>
      'Tu versión de EXOM se ha quedado obsoleta. Actualiza la app para continuar.';

  @override
  String get creditsOption => 'Créditos';

  @override
  String get creditsOptionDescription =>
      'Tecnología y herramientas del producto';

  @override
  String get logOutButton => 'Cerrar sesión';

  @override
  String get settingsPageTitle => 'Ajustes';

  @override
  String get updateStoreNotOpenedError =>
      'No se pudo abrir la tienda de aplicaciones.';

  @override
  String get updateStoreRetryHint => 'Pulsa «Actualizar» para reintentar.';

  @override
  String get privacyPolicyNotOpenedError =>
      'No se pudo abrir la política de privacidad.';

  @override
  String get supportPageNotOpenedError =>
      'No se pudo abrir la página de soporte.';

  @override
  String get mailAppNotOpenedError =>
      'No se pudo abrir la aplicación de correo.';

  @override
  String themeAppliedNotification(String themeLabel) {
    return 'Tema $themeLabel aplicado';
  }

  @override
  String unitsAppliedNotification(String unitLabel) {
    return 'Unidades $unitLabel aplicadas';
  }

  @override
  String languageAppliedNotification(String languageLabel) {
    return 'Idioma $languageLabel aplicado';
  }

  @override
  String get notificationsEnabledMessage =>
      'Notificaciones activadas para este dispositivo';

  @override
  String get notificationsDisabledMessage =>
      'Notificaciones desactivadas en este dispositivo';

  @override
  String get cacheDeletedMessage => 'Caché sin conexión borrada correctamente';

  @override
  String get settingsSubtitle => 'Tema, idioma, avisos y cuenta';

  @override
  String get settingsThemeLabel => 'Tema';

  @override
  String get settingsUnitsHint =>
      'Métrico usa kilos y centímetros. Imperial usa libras y pulgadas.';

  @override
  String get clearCacheSheetBody =>
      'Se borrarán los datos guardados en este móvil para usar EXOM sin conexión. Volverán a descargarse cuando tengas conexión.';

  @override
  String get settingsPushEnableFailed =>
      'No se pudieron activar las notificaciones push. Sigue desactivado.';

  @override
  String get settingsPushDisableFailed =>
      'No se pudieron desactivar las notificaciones push. Sigue activado.';

  @override
  String get settingsSwitchEnableFailed =>
      'No se pudo activar. Sigue desactivado.';

  @override
  String get settingsSwitchDisableFailed =>
      'No se pudo desactivar. Sigue activado.';

  @override
  String deleteAccountConfirmHelper(String word) {
    return 'El botón se activa cuando escribes $word.';
  }

  @override
  String get clearCacheActiveWorkTitle => '¿Borrar la caché local?';

  @override
  String get clearCacheActiveWorkMessage =>
      'Tienes un circuito sin terminar en este dispositivo. Si borras la caché, se perderá su progreso y no podrás retomarlo.';

  @override
  String get clearCacheConfirmButton => 'Borrar caché';

  @override
  String get logoutUnfinishedWorkoutTitle =>
      'Tienes un entrenamiento sin terminar';

  @override
  String get logoutUnfinishedWorkoutBody =>
      'Se conserva en este dispositivo y lo verás al volver a entrar con esta cuenta.';

  @override
  String get logoutUnfinishedWorkoutConfirm => 'Cerrar sesión';

  @override
  String get retry => 'Reintentar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get previous => 'Anterior';

  @override
  String get continueButton => 'Continuar';

  @override
  String get update => 'Actualizar';

  @override
  String get created => 'Creado';

  @override
  String get help => 'Ayuda';

  @override
  String get feedback => 'Feedback';

  @override
  String get settings => 'Ajustes';

  @override
  String get history => 'Historial';

  @override
  String get image => 'Imagen';

  @override
  String get video => 'Vídeo';

  @override
  String get reviewed => 'Revisado';

  @override
  String get pending => 'Pendiente';

  @override
  String get today => 'Hoy';

  @override
  String get weight => 'Peso';

  @override
  String get height => 'Altura';

  @override
  String get streak => 'Racha';

  @override
  String get days => 'días';

  @override
  String get hours => 'horas';

  @override
  String get years => 'años';

  @override
  String get sleep => 'Sueño';

  @override
  String get progress => 'Progreso';

  @override
  String get notes => 'Notas';

  @override
  String get meals => 'Comidas';

  @override
  String get training => 'Entrenamiento';

  @override
  String get exercises => 'Ejercicios';

  @override
  String get nutrition => 'Nutrición';

  @override
  String get recovery => 'Recuperación';

  @override
  String get general => 'General';

  @override
  String get quality => 'Calidad';

  @override
  String get hydration => 'Hidratación';

  @override
  String get mood => 'Ánimo';

  @override
  String get stress => 'Estrés';

  @override
  String get effort => 'Esfuerzo';

  @override
  String get sessions => 'Sesiones';

  @override
  String get completed => 'Completado';

  @override
  String get achievements => 'Logros';

  @override
  String get challenges => 'Retos';

  @override
  String get profile => 'Perfil';

  @override
  String get calendar => 'Calendario';

  @override
  String get diets => 'Dietas';

  @override
  String get restTimerTitle => 'Descanso';

  @override
  String restTimerNextExercise(String name) {
    return 'Siguiente: $name';
  }

  @override
  String get restTimerSkip => 'Saltar';

  @override
  String get completeSetButton => 'Completar serie';

  @override
  String get exerciseCompleted => '¡Ejercicio completado!';

  @override
  String exerciseSetProgress(int current, int total) {
    return 'Serie $current / $total';
  }

  @override
  String get startCircuitButton => 'Comenzar circuito';

  @override
  String get completeCircuitButton => 'Circuito completado';

  @override
  String get markCircuitPendingButton => 'Marcar circuito pendiente';

  @override
  String get circuitRoundRestTitle => 'Descanso de ronda';

  @override
  String circuitRoundProgress(int current, int total) {
    return 'Ronda $current / $total';
  }

  @override
  String circuitExerciseProgress(int current, int total) {
    return 'Ejercicio $current / $total';
  }

  @override
  String exerciseSeriesProgress(int completed, int total) {
    return '$completed/$total series';
  }

  @override
  String get activeExerciseExecuting => 'En ejecución';

  @override
  String get activeExerciseResting => 'Descansando';

  @override
  String activeExerciseLastWeight(String weight) {
    return 'Último peso: $weight kg';
  }

  @override
  String get activeExerciseCloseTitle => 'Salir del ejercicio';

  @override
  String activeExerciseCloseMessage(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total series',
      one: '1 serie',
    );
    return 'Has completado $completed de $_temp0. Podrás retomarlo después.';
  }

  @override
  String get activeExerciseDiscardTitle => 'Descartar progreso anterior';

  @override
  String get activeExerciseDiscardMessage =>
      'Hay un ejercicio activo guardado de otro entrenamiento. Si continúas, se descartará ese progreso local.';

  @override
  String get activeExerciseDiscardAction => 'Descartar y continuar';

  @override
  String get activeExerciseNoVideo => 'Vídeo no disponible';

  @override
  String get startExerciseButton => 'Empezar ejercicio';

  @override
  String get resumeExerciseButton => 'Continuar ejercicio';

  @override
  String get markExercisePendingButton => 'Marcar como pendiente';

  @override
  String setPerformanceTitle(int setNumber) {
    return 'Serie $setNumber';
  }

  @override
  String setPerformancePrescription(String prescription) {
    return 'Objetivo: $prescription';
  }

  @override
  String setPerformancePrevious(String performance) {
    return 'Anterior: $performance';
  }

  @override
  String get setPerformanceReps => 'Repeticiones realizadas';

  @override
  String get setPerformanceSeconds => 'Segundos realizados';

  @override
  String get setPerformanceWeightOptional => 'Peso usado (opcional)';

  @override
  String get setPerformanceRirOptional => 'RIR alcanzado (opcional)';

  @override
  String get setPerformanceRepsError => 'Introduce al menos 1 repetición';

  @override
  String get setPerformanceSecondsError => 'Introduce al menos 1 segundo';

  @override
  String get setPerformanceWeightError => 'El peso no puede ser negativo';

  @override
  String get setPerformanceRirError => 'El RIR debe ser un entero entre 0 y 10';

  @override
  String get setPerformanceDataError =>
      'Introduce repeticiones, segundos o peso';

  @override
  String get completeWithoutTracking => 'Completar sin registrar';

  @override
  String get completeTrainingConfirmTitle =>
      '¿Completar todo el entrenamiento?';

  @override
  String get completeTrainingConfirmMessage =>
      'Se marcarán como completados todos los ejercicios pendientes. Esta acción respetará los registros y evidencias obligatorios.';

  @override
  String get completeTrainingRpeLabel => 'RPE (obligatorio, 1–10)';

  @override
  String get completeTrainingRpeExplanation =>
      'El RPE indica cuánto esfuerzo sentiste al entrenar: 1 es muy fácil y 10 es tu máximo esfuerzo.';

  @override
  String get completeTrainingConfirmAction => 'Completar todo';

  @override
  String get completeTrainingTrackingRequired =>
      'Registra el rendimiento obligatorio de todas las series antes de completar todo.';

  @override
  String get completeTrainingSheetTitle => 'Terminar sesión';

  @override
  String get completeTrainingSheetAction => 'Terminar sesión';

  @override
  String get completeTrainingRpeQuestion => '¿Cuánto te ha costado? (RPE)';

  @override
  String get circuitExerciseRestTitle => 'Descanso entre ejercicios';

  @override
  String get feedbackQueued =>
      'Feedback en cola. Puedes seguir navegando mientras se sube.';

  @override
  String get feedbackUploadFailed => 'No se pudo subir el feedback.';

  @override
  String get weightInputTitle => '¿Peso utilizado?';

  @override
  String get weightInputHint => 'ej. 20 (opcional)';

  @override
  String get weightInputSkip => 'Omitir';

  @override
  String get weightInputSave => 'Guardar';

  @override
  String weightBadgeLabel(String weight) {
    return '$weight kg';
  }

  @override
  String get feedbackSelectImage => 'Imagen';

  @override
  String get feedbackSelectVideo => 'Vídeo';

  @override
  String get feedbackFromCamera => 'Desde cámara';

  @override
  String get feedbackFromGallery => 'Desde galería';

  @override
  String get feedbackUploading => 'Subiendo...';

  @override
  String get feedbackSendFromExercise => 'Enviar feedback';

  @override
  String feedbackChosenFileA11y(String kind, String duration) {
    return '$kind, $duration';
  }

  @override
  String get circuitFeedbackAction => 'Enviar vídeos';

  @override
  String get circuitFeedbackTitle => 'Vídeos del circuito';

  @override
  String get circuitFeedbackDescription =>
      'Añade un vídeo y una nota opcional a los ejercicios que quieras revisar.';

  @override
  String circuitFeedbackSendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enviar $count vídeos',
      one: 'Enviar 1 vídeo',
    );
    return '$_temp0';
  }

  @override
  String get errorNetwork => 'Error de red';

  @override
  String get errorAccountLocked =>
      'Cuenta bloqueada — contacta a tu entrenador';

  @override
  String get errorSessionExpired => 'Sesión expirada. Inicia sesión nuevamente';

  @override
  String get errorForbidden => 'No tienes permisos para realizar esta acción';

  @override
  String get errorNotFound => 'Recurso no encontrado';

  @override
  String get errorServer => 'Error del servidor. Inténtalo más tarde';

  @override
  String get retryButton => 'Reintentar';

  @override
  String get contactSupportButton => 'Contactar soporte';

  @override
  String get viewOfflineButton => 'Ver sin conexión';

  @override
  String get goToCalendarButton => 'Ir al calendario';

  @override
  String get goHomeButton => 'Inicio';

  @override
  String get serverErrorTitle => 'Algo salió mal';

  @override
  String get serverErrorMessage => 'El servidor no pudo procesar tu solicitud';

  @override
  String serverErrorMessageWithCode(String code) {
    return 'Error $code. El servidor no pudo procesar tu solicitud';
  }

  @override
  String get noConnectionTitle => 'Sin conexión a internet';

  @override
  String get noConnectionMessage =>
      'Comprueba tu conexión e inténtalo de nuevo';

  @override
  String get notFoundTitle => 'Contenido no disponible';

  @override
  String get notFoundMessage =>
      'No encontramos lo que buscas. Puede que haya sido eliminado o aún no está disponible';

  @override
  String get selectedDateLabel => 'la fecha seleccionada';

  @override
  String get measureNeck => 'Cuello';

  @override
  String get measureShoulders => 'Hombros';

  @override
  String get measureChest => 'Pecho';

  @override
  String get measureArm => 'Brazo';

  @override
  String get measureForearm => 'Antebrazo';

  @override
  String get leftSideLabel => 'Izquierda';

  @override
  String get rightSideLabel => 'Derecha';

  @override
  String get leftSideShortLabel => 'Izq.';

  @override
  String get rightSideShortLabel => 'Der.';

  @override
  String get measureWaist => 'Cintura';

  @override
  String get measureHips => 'Caderas';

  @override
  String get measureThigh => 'Muslo';

  @override
  String get measureCalf => 'Gemelo';

  @override
  String get metricsMeasureSheetKicker => '06 · Medidas';

  @override
  String metricsMeasureLast(String value, String date) {
    return 'Última: $value · $date';
  }

  @override
  String get metricsMeasureEdited => 'Editada';

  @override
  String get metricsMeasureTapZone => 'Toca una zona para medirla';

  @override
  String get metricsMeasureDone => 'Hecho';

  @override
  String get metricsMeasureLeftInitial => 'I';

  @override
  String get metricsMeasureRightInitial => 'D';

  @override
  String metricsMeasureZoneLeft(String zone) {
    return '$zone, lado izquierdo';
  }

  @override
  String metricsMeasureZoneRight(String zone) {
    return '$zone, lado derecho';
  }

  @override
  String get noTrainingsAssigned => 'No tienes entrenamientos asignados';

  @override
  String get noTrainingsAssignedSubtitle =>
      'Tu entrenador aún no te ha asignado un plan';

  @override
  String get noActivitiesThisMonth => 'Sin actividades este mes';

  @override
  String get noActivitiesThisMonthSubtitle =>
      'No hay entrenamientos ni dietas programados';

  @override
  String get noPastTrainingsThisMonth =>
      'Sin entrenamientos anteriores este mes';

  @override
  String get noPastTrainingsThisMonthSubtitle =>
      'Aquí verás los entrenamientos de los días pasados.';

  @override
  String get onboardingWelcomeTitle => '¡Bienvenido a EXOM!';

  @override
  String get onboardingWelcomeDescription =>
      'Configura tu perfil en unos pocos pasos para que tu entrenador pueda personalizar tu plan.';

  @override
  String get onboardingStartButton => 'Empezar';

  @override
  String get onboardingDoItLaterButton => 'Hacerlo después';

  @override
  String get onboardingBasicsTitle => 'Datos básicos';

  @override
  String get onboardingFirstNameLabel => 'Nombre';

  @override
  String get onboardingLastNameLabel => 'Apellido';

  @override
  String get onboardingBirthDateLabel => 'Fecha de nacimiento';

  @override
  String get onboardingAvatarLabel => 'Foto de perfil (opcional)';

  @override
  String get onboardingBodyTitle => 'Tu cuerpo';

  @override
  String get onboardingHeightLabel => 'Altura (cm)';

  @override
  String get onboardingWeightLabel => 'Peso (kg)';

  @override
  String get onboardingGoalsTitle => 'Tus objetivos';

  @override
  String get onboardingLevelLabel => 'Nivel';

  @override
  String get onboardingMainGoalLabel => 'Objetivo principal';

  @override
  String get onboardingMuscleMassGoalLabel =>
      'Meta de masa muscular (kg, opcional)';

  @override
  String get onboardingTargetCaloriesLabel => 'Calorías objetivo (opcional)';

  @override
  String get onboardingFirstNameRequired => 'Introduce tu nombre';

  @override
  String get onboardingLastNameRequired => 'Introduce tu apellido';

  @override
  String get onboardingCompleteProfileButton => 'Completar perfil';

  @override
  String get onboardingSummaryTitle => 'Resumen';

  @override
  String get onboardingConfirmButton => 'Confirmar';

  @override
  String get onboardingEditButton => 'Editar';

  @override
  String onboardingProgressComplete(int percent) {
    return 'Perfil $percent% completo';
  }

  @override
  String get onboardingProfileIncomplete => 'Perfil incompleto';

  @override
  String get onboardingProfileHalfDone => 'Perfil a medias';

  @override
  String get onboardingProfileAlmostComplete => 'Perfil casi completo';

  @override
  String get onboardingProfileComplete => 'Perfil completo';

  @override
  String onboardingProfileCompletionA11y(String label, int percent) {
    return '$label, $percent %';
  }

  @override
  String get onboardingSkipButton => 'Saltar';

  @override
  String get onboardingNextButton => 'Siguiente';

  @override
  String get onboardingSubmittingMessage => 'Guardando tu perfil...';

  @override
  String get onboardingSuccessMessage => '¡Perfil completado!';

  @override
  String get onboardingErrorMessage =>
      'Error al guardar el perfil. Inténtalo de nuevo.';

  @override
  String get onboardingWelcomeKicker => 'Bienvenido a EXOM';

  @override
  String get onboardingWelcomeHeadlineFirst => 'Tu cambio.';

  @override
  String get onboardingWelcomeHeadlineSecond => 'Con mi método.';

  @override
  String get onboardingMethodOneTitle => 'Parto de tu realidad.';

  @override
  String get onboardingMethodOneBody =>
      'Antes de nada, tu punto de partida: cuéntame cómo eres y cómo es tu vida.';

  @override
  String get onboardingMethodTwoTitle => 'Sabes qué hacer.';

  @override
  String get onboardingMethodTwoBody =>
      'Con tu plan en la app, cada día sabes qué toca: tu entrenamiento, tu alimentación y tu evolución.';

  @override
  String get onboardingMethodThreeTitle => 'Lo ajusto contigo.';

  @override
  String get onboardingMethodThreeBody =>
      'Reviso cómo vas y ajusto el plan contigo, según tu progreso.';

  @override
  String get onboardingWelcomeSteps =>
      'Vamos a preparar tu perfil en cuatro pasos. Te llevará un minuto y podrás cambiarlo cuando quieras.';

  @override
  String get onboardingBasicsHeadlineFirst => 'Datos básicos.';

  @override
  String get onboardingBasicsHeadlineSecond => 'Parto de tu realidad.';

  @override
  String get onboardingBodyHeadlineFirst => 'Tu cuerpo.';

  @override
  String get onboardingBodyHeadlineSecond => 'Tu punto de partida.';

  @override
  String get onboardingGoalsHeadlineFirst => 'Tus objetivos.';

  @override
  String get onboardingGoalsHeadlineSecond => 'Conmigo a tu lado.';

  @override
  String get onboardingSummaryHeadlineFirst => 'Resumen.';

  @override
  String get onboardingSummaryHeadlineSecond => 'Vamos a por tu cambio.';

  @override
  String get onboardingTargetsLabel => 'Metas';

  @override
  String get onboardingNumeralHint =>
      'Toca la cifra para escribirla. Los decimales llevan coma.';

  @override
  String onboardingStepDecrease(String step) {
    return 'Restar $step';
  }

  @override
  String onboardingStepIncrease(String step) {
    return 'Sumar $step';
  }

  @override
  String get onboardingNumberInvalid => 'Introduce un número válido.';

  @override
  String get onboardingNumberNotPositive => 'Introduce un valor mayor que 0.';

  @override
  String get onboardingPreviousStep => 'Paso anterior';

  @override
  String get onboardingSaveErrorTitle => 'Error al guardar el perfil.';

  @override
  String get onboardingSaveErrorBody =>
      'Inténtalo de nuevo; tus datos siguen aquí.';

  @override
  String get continueDraftRecap => 'Continuar borrador';

  @override
  String get recapAlreadySubmittedThisWeek =>
      'Ya tienes un recap subido esta semana';

  @override
  String get tutorialPromptTitle => '¿Quieres un recorrido rápido?';

  @override
  String get tutorialPromptDescription =>
      'Te enseñamos las secciones principales de la app en unos segundos.';

  @override
  String get tutorialStartButton => 'Empezar guía';

  @override
  String get tutorialSkipButton => 'Omitir';

  @override
  String get promptDontShowAgain => 'No volver a mostrar';

  @override
  String get recapSundayPromptTitle => 'Hoy toca tu recap';

  @override
  String get recapSundayPromptBody =>
      'Cuéntame cómo ha ido la semana. Son cinco pasos.';

  @override
  String get recapSundayPromptFill => 'Rellenar recap';

  @override
  String get tutorialHomeTitle => 'Inicio';

  @override
  String get tutorialHomeDesc =>
      'Tu panel diario. Consulta el entreno, dieta y estadísticas del día de un vistazo.';

  @override
  String get tutorialTrainingsTitle => 'Entrenamientos';

  @override
  String get tutorialTrainingsDesc =>
      'Consulta y completa tus rutinas diarias. Marca cada ejercicio a medida que avanzas.';

  @override
  String get tutorialDietsTitle => 'Dietas';

  @override
  String get tutorialDietsDesc =>
      'Sigue tu plan de comidas personalizado. Marca las comidas a lo largo del día.';

  @override
  String get tutorialCalendarTitle => 'Calendario';

  @override
  String get tutorialCalendarDesc =>
      'Consulta tu agenda completa. Revisa entrenos y comidas pasados y próximos.';

  @override
  String get tutorialChallengesTitle => 'Retos';

  @override
  String get tutorialChallengesDesc =>
      'Consigue logros y mantén tus rachas. Mantente motivado con objetivos.';

  @override
  String get tutorialProfileTitle => 'Perfil';

  @override
  String get tutorialProfileDesc =>
      'Pulsa el icono de persona en la barra superior para ver tu perfil, estadísticas y métricas corporales.';

  @override
  String get tutorialRecapTitle => 'Recap semanal';

  @override
  String get tutorialRecapDesc =>
      'Abre el menú (arriba a la derecha) para encontrar el recap semanal. Resume tu semana para tu entrenador.';

  @override
  String get tutorialFeedbackTitle => 'Feedback';

  @override
  String get tutorialFeedbackDesc =>
      'También en el menú. Envía dudas, incidencias o feedback directamente a tu entrenador.';

  @override
  String get tutorialNextButton => 'Siguiente';

  @override
  String get tutorialDoneButton => 'Listo';

  @override
  String tutorialStepProgress(int current, int total) {
    return 'Paso $current de $total';
  }

  @override
  String get deleteAccountOption => 'Eliminar cuenta';

  @override
  String get deleteAccountDescription =>
      'Elimina permanentemente tu cuenta y todos tus datos';

  @override
  String get deleteAccountDialogTitle => '¿Eliminar tu cuenta?';

  @override
  String get deleteAccountDialogBody =>
      'Esta acción es permanente y no se puede deshacer. Se eliminarán tu perfil, métricas, progreso, planes, feedback y archivos subidos.';

  @override
  String get deleteAccountConfirmHint => 'Escribe ELIMINAR para confirmar';

  @override
  String get deleteAccountConfirmWord => 'ELIMINAR';

  @override
  String get deleteAccountConfirmButton => 'Eliminar cuenta';

  @override
  String get deleteAccountCancelButton => 'Cancelar';

  @override
  String get deleteAccountSuccessMessage => 'Cuenta eliminada correctamente';

  @override
  String get deleteAccountErrorMessage =>
      'No se pudo eliminar la cuenta. Inténtalo de nuevo.';

  @override
  String get dangerZoneTitle => 'Zona peligrosa';

  @override
  String get notificationsTitle => 'Notificaciones';

  @override
  String notificationsBellLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Notificaciones, $count sin leer',
      zero: 'Notificaciones',
    );
    return '$_temp0';
  }

  @override
  String get notificationsEmpty => 'No tienes notificaciones';

  @override
  String get notificationsMarkAllRead => 'Marcar todas';

  @override
  String get notificationsDeleteRead => 'Eliminar leídas';

  @override
  String get notificationsDeleteReadDialogTitle =>
      '¿Eliminar notificaciones leídas?';

  @override
  String get notificationsDeleteReadDialogBody =>
      'Se eliminarán de forma permanente todas las notificaciones que ya has leído.';

  @override
  String get notificationsDeleteReadConfirm => 'Eliminar';

  @override
  String get exportWeeklyDietButton => 'Exportar dieta semanal';

  @override
  String get exportDietButton => 'Exportar menú o lista de la compra';

  @override
  String get exportPeriodTitle => 'Elige un periodo';

  @override
  String get exportThisWeek => 'Esta semana';

  @override
  String get exportFullMonth => 'Mes completo';

  @override
  String get exportMenu => 'Menú';

  @override
  String get dietPeriodEmpty => 'No hay dietas asignadas en este periodo';

  @override
  String get monthlyDietPdfTitle => 'Menú mensual';

  @override
  String get monthlyShoppingListPdfTitle => 'Lista de la compra mensual';

  @override
  String get monthlyShoppingListEmpty =>
      'No hay ingredientes en las comidas de este mes';

  @override
  String get weeklyDietPdfTitle => 'Dieta semanal';

  @override
  String get weeklyDietNoDiet => 'Sin dieta asignada';

  @override
  String get weeklyDietIngredients => 'Ingredientes';

  @override
  String get weeklyDietAlternatives => 'Alternativa';

  @override
  String get weeklyDietPreparing => 'Preparando PDF…';

  @override
  String get weeklyDietEmpty => 'No hay dietas asignadas esta semana';

  @override
  String get weeklyDietExportError =>
      'No se pudo generar el PDF. Inténtalo de nuevo.';

  @override
  String get weeklyDietPrint => 'Imprimir';

  @override
  String get weeklyDietShare => 'Compartir';

  @override
  String get weeklyExportFormatTitle => '¿Qué quieres exportar?';

  @override
  String get weeklyExportMenu => 'Menú semanal';

  @override
  String get weeklyExportShoppingList => 'Lista de la compra';

  @override
  String get weeklyVariantSelectorTitle => 'Elegir alternativas';

  @override
  String get weeklyVariantMain => 'Principal';

  @override
  String get weeklyGenerateShoppingList => 'Generar lista';

  @override
  String get weeklyShoppingListPdfTitle => 'Lista de la compra';

  @override
  String get weeklyShoppingListEmpty =>
      'No hay ingredientes en las comidas de esta semana';

  @override
  String get shoppingListSetupFirst => 'Elige tus';

  @override
  String get shoppingListSetupSecond => 'alternativas.';

  @override
  String shoppingListMealsWithOptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'comidas',
      one: 'comida',
    );
    return '$_temp0';
  }

  @override
  String get shoppingListMealsWithOptionsFoot => 'con alternativa';

  @override
  String get shoppingListSetupNote =>
      'La lista se genera con la opción elegida de cada comida.';

  @override
  String shoppingListQuestion(String day, String meal) {
    return '$day · $meal';
  }

  @override
  String shoppingListWeekRange(String start, String end) {
    return 'Semana del $start al $end';
  }

  @override
  String get shoppingListResultFirst => 'Tu lista.';

  @override
  String get shoppingListResultSecondWeek => 'Esta semana.';

  @override
  String get shoppingListResultSecondMonth => 'Este mes.';

  @override
  String shoppingListResultSecondWeekOf(String start) {
    return 'Semana del $start.';
  }

  @override
  String shoppingListProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'productos',
      one: 'producto',
    );
    return '$_temp0';
  }

  @override
  String shoppingListCheckedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count marcados',
      one: '$count marcado',
    );
    return '$_temp0';
  }

  @override
  String get shoppingListShare => 'Compartir lista';

  @override
  String get ingredientToTaste => 'al gusto';

  @override
  String get ingredientUnitG => 'g';

  @override
  String get ingredientUnitMl => 'ml';

  @override
  String ingredientUnitPiece(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'unidades',
      one: 'unidad',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitTablespoon(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cucharadas',
      one: 'cucharada',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitTeaspoon(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cucharaditas',
      one: 'cucharadita',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitHandful(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'puñados',
      one: 'puñado',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitSlice(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'rebanadas',
      one: 'rebanada',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitPalm(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'palmas',
      one: 'palma',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitFist(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'puños',
      one: 'puño',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitLadle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cucharones',
      one: 'cucharón',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitColdCutSlice(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'lonchas',
      one: 'loncha',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitGlass(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vasos',
      one: 'vaso',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitCup(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tazas',
      one: 'taza',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitBowl(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'boles',
      one: 'bol',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitFinger(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dedos',
      one: 'dedo',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitPinch(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pizcas',
      one: 'pizca',
    );
    return '$_temp0';
  }

  @override
  String ingredientUnitServing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'raciones',
      one: 'ración',
    );
    return '$_temp0';
  }

  @override
  String get lastSetVideoReminderOption =>
      'Recordatorio de vídeo de última serie';

  @override
  String get lastSetVideoReminderDescription =>
      'Avisa antes de comenzar una última serie que requiere vídeo';

  @override
  String get trainingSyncConflict => 'Conflicto: requiere revisión';

  @override
  String get trainingSyncReceiptMissing =>
      'Falta la confirmación: reintenta la sincronización';

  @override
  String get trainingSyncBlocked =>
      'Sincronización bloqueada: una acción ha fallado';

  @override
  String get trainingSyncFailed => 'La sincronización ha fallado: reinténtala';

  @override
  String get trainingFeedbackMissing =>
      'Falta la evidencia del feedback: requiere revisión';

  @override
  String get trainingFeedbackFailed =>
      'El feedback ha fallado: revisa la subida';

  @override
  String get trainingFeedbackWaiting =>
      'Esperando la confirmación del feedback';

  @override
  String get trainingPendingSync => 'Pendiente de sincronización';

  @override
  String get trainingRetryCompletion => 'Reintentar finalización';

  @override
  String trainingPendingOverline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pendientes de finalizar',
      one: 'Pendiente de finalizar',
    );
    return '$_temp0';
  }

  @override
  String get trainingMoreOptions => 'Más opciones';

  @override
  String get trainingDiscardSession => 'Descartar sesión';

  @override
  String get trainingNoticeClose => 'Cerrar aviso';

  @override
  String get trainingPendingFinalize => 'Pendiente de finalizar';

  @override
  String get trainingContinue => 'Continuar entrenando';

  @override
  String get trainingFinalize => 'Finalizar';

  @override
  String get trainingsContinueSessionButton => 'Continuar sesión';

  @override
  String get trainingsRestDayFirst => 'Día de';

  @override
  String get trainingsRestDaySecond => 'descanso.';

  @override
  String get trainingsNoPlanFirst => 'Sin plan.';

  @override
  String get trainingsNoPlanSecond => 'Todavía.';

  @override
  String get trainingsHistoryPreviousMonth => 'Mes anterior';

  @override
  String get trainingsHistoryNextMonth => 'Mes siguiente';

  @override
  String get trainingsTodayHeadlineFirst => 'Hoy sabes';

  @override
  String get trainingsTodayHeadlineSecond => 'qué hacer.';

  @override
  String get trainingsFigureMinutesApprox => 'min aprox.';

  @override
  String get trainingsHistoryDone => 'Hecha';

  @override
  String get trainingDraftRecoveryFailed =>
      'No se pudo recuperar el borrador. Los datos guardados siguen disponibles.';

  @override
  String get trainingLastSetVideoRequired =>
      'Completa cada ejercicio y adjunta el vídeo de su última serie.';

  @override
  String trainingLastSetVideoMissingFor(String exercises) {
    return 'Falta el vídeo de la última serie de: $exercises.';
  }

  @override
  String get trainingLastSetVideoOpenExercise => 'Ir al ejercicio';

  @override
  String trainingFeedbackFailedFor(String exercises) {
    return 'No se pudo enviar el vídeo de: $exercises';
  }

  @override
  String trainingFeedbackWaitingFor(String exercises) {
    return 'Esperando el vídeo de: $exercises';
  }

  @override
  String get lastSetVideoPending => 'Vídeo pendiente de enviar';

  @override
  String get lastSetVideoSending => 'Enviando el vídeo';

  @override
  String get lastSetVideoSent => 'Vídeo enviado';

  @override
  String get lastSetVideoMissing => 'Falta el vídeo de la última serie';

  @override
  String lastSetVideoFailed(String reason) {
    return 'No se pudo enviar el vídeo: $reason';
  }

  @override
  String lastSetVideoMemberFailed(String exercise, String reason) {
    return '$exercise: no se pudo enviar el vídeo ($reason)';
  }

  @override
  String get lastSetVideoReasonFileMissing =>
      'el archivo ya no está en el móvil';

  @override
  String get lastSetVideoReasonTooLarge => 'el archivo es demasiado grande';

  @override
  String get lastSetVideoReasonUnsupported => 'el formato no es compatible';

  @override
  String get lastSetVideoReasonPreparation => 'no se pudo preparar el vídeo';

  @override
  String get lastSetVideoReasonRejected => 'el servidor no lo aceptó';

  @override
  String get lastSetVideoRerecord => 'Volver a grabar';

  @override
  String lastSetVideoRerecordFor(String exercise) {
    return 'Volver a grabar el vídeo de $exercise';
  }

  @override
  String get lastSetVideoRerecordFailed =>
      'No se pudo guardar el nuevo vídeo. El anterior sigue en el móvil.';

  @override
  String get pendingEvidenceExerciseUnnamed => 'Ejercicio de un entreno';

  @override
  String get pendingEvidenceExerciseGeneric => 'Ejercicio';

  @override
  String get pendingFeedbackError =>
      'No se pudo enviar el feedback. Tu evidencia se conserva; reintenta o revisa la subida.';

  @override
  String get pendingFeedbackQueuedRetry =>
      'Se reintentará solo. Tu evidencia se conserva.';

  @override
  String pendingEvidenceExercise(String exercise) {
    return 'Ejercicio: $exercise';
  }

  @override
  String get pendingUploadsOption => 'Subidas pendientes';

  @override
  String get pendingUploadsDescription =>
      'Revisa, reintenta o elimina evidencias que aún no se han sincronizado';

  @override
  String get pendingUploadsTitle => 'Subidas pendientes';

  @override
  String get pendingUploadsEmpty => 'No hay subidas pendientes';

  @override
  String pendingUploadAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count intentos',
      one: '1 intento',
    );
    return '$_temp0';
  }

  @override
  String get pendingUploadDelete => 'Eliminar';

  @override
  String get pendingUploadDeleteTitle => '¿Eliminar esta evidencia?';

  @override
  String get pendingSyncDeleteTitle => '¿Eliminar este cambio sin sincronizar?';

  @override
  String get pendingUploadDeleteMessage =>
      'También se eliminará la acción de progreso que depende de ella.';

  @override
  String get pendingUploadRetry => 'Reintentar';

  @override
  String get pendingUploadQueuedStatus => 'En cola';

  @override
  String get pendingUploadUploadingStatus => 'Subiendo';

  @override
  String get pendingUploadCompletedStatus => 'Completada';

  @override
  String get pendingUploadFailedStatus => 'Fallida';

  @override
  String get lastSetReminderTitle => 'Última serie';

  @override
  String lastSetReminderMessage(String exerciseName) {
    return 'Necesitamos un vídeo de $exerciseName. Puedes adjuntarlo ahora o al terminar el circuito.';
  }

  @override
  String get doNotShowAgain => 'No mostrar de nuevo';

  @override
  String get attachAtEnd => 'Al terminar';

  @override
  String get attachNow => 'Adjuntar ahora';

  @override
  String get recordNow => 'Grabar ahora';

  @override
  String get chooseFromGallery => 'Elegir de la galería';

  @override
  String requiredCircuitVideos(String circuitName) {
    return '$circuitName · vídeos obligatorios';
  }

  @override
  String get setPerformanceMinutes => 'Minutos';

  @override
  String get circuitSaveError =>
      'No se pudo guardar el circuito. Tus datos siguen aquí; vuelve a intentarlo.';

  @override
  String get circuitLastRoundVideoSaveError =>
      'No se pudo guardar el vídeo. La ronda está guardada; te lo pediremos al terminar.';

  @override
  String get mediaPickerPermissionTitle => 'Permiso necesario';

  @override
  String get mediaPickerPermissionMessage =>
      'Da acceso a la cámara o a la galería desde Ajustes y vuelve a intentarlo.';

  @override
  String get mediaPickerErrorTitle => 'No se pudo abrir el archivo';

  @override
  String get mediaPickerErrorMessage =>
      'Prueba de nuevo o elige un archivo de la galería.';

  @override
  String get mediaPickerFileMessage =>
      'No se pudo leer o guardar el archivo. Comprueba el espacio disponible y vuelve a intentarlo.';

  @override
  String get upcomingLastSetTitle => 'Prepárate para grabar';

  @override
  String get upcomingLastSetMessage =>
      'La siguiente es la última serie. Tendrás que grabarla.';

  @override
  String get currentLastSetMessage =>
      'Coloca el móvil y graba la serie completa. Después la registrarás.';

  @override
  String get currentLastSetTitle => 'Graba esta serie';

  @override
  String get typedLastSetVideoTitle => 'Falta el vídeo';

  @override
  String get typedLastSetVideoMessage =>
      'Serie anotada. Adjunta su vídeo para guardarla y completar el ejercicio.';

  @override
  String get lastSetRecordSet => 'Grabar serie';

  @override
  String get lastSetUploadFromGallery => 'Subir de galería';

  @override
  String get lastSetRegisterWithoutVideo => 'Registrar sin vídeo';

  @override
  String get lastSetVideoReady => 'Vídeo listo';

  @override
  String lastSetVideoReadyWithDurationA11y(String duration) {
    return 'Vídeo listo, duración $duration';
  }

  @override
  String get lastSetVideoRetake => 'Repetir';

  @override
  String get lastSetVideoRemove => 'Quitar';

  @override
  String get lastSetVideoSendsOnSave =>
      'El vídeo se enviará al guardar la serie.';

  @override
  String get lastSetVideoSaveError =>
      'No se pudo guardar el vídeo. La serie no se ha registrado; inténtalo de nuevo.';

  @override
  String get understood => 'Entendido';

  @override
  String get attachLastSetVideo => 'Adjunta el vídeo de tu última serie';

  @override
  String get lastSetVideoRequiredDescription =>
      'Es obligatorio para completar este ejercicio.';

  @override
  String get lastSetVideoRecoveryError =>
      'No se pudo recuperar el vídeo de tu última serie. Grábalo o elígelo de nuevo.';

  @override
  String get videoReadyTitle => 'Vídeo preparado';

  @override
  String get optionalComment => 'Comentario opcional';

  @override
  String get changeVideo => 'Cambiar';

  @override
  String get useVideo => 'Usar vídeo';

  @override
  String get dietHistoryTitle => 'Histórico de dietas';

  @override
  String get dietHistoryReadOnly =>
      'Solo lectura. Estas copias no cambian tu plan actual.';

  @override
  String get dietHistoryEmpty => 'No hay copias conservadas para esta fecha.';

  @override
  String get dietHistoryLegacy =>
      'Contenido disponible al migrar; puede no reflejar ediciones anteriores.';

  @override
  String get dietHistoryMissing =>
      'Hay comidas registradas sin detalle histórico conservado:';

  @override
  String get dietHistoryLoadError =>
      'No se pudo cargar el histórico. Cierra y vuelve a intentarlo.';

  @override
  String get pendingSyncFailuresTitle => 'Acciones pendientes con error';

  @override
  String get pendingSyncFailedStatus => 'No se pudo sincronizar el progreso';

  @override
  String get pendingSyncDeleteMessage =>
      'Se eliminará esta acción pendiente. El cambio local dejará de intentarse.';

  @override
  String get feedbackOfflineMessage =>
      'Sin conexión a internet. Tus evidencias pendientes siguen guardadas.';

  @override
  String get pendingUploadPreparingStatus => 'Preparando archivo';

  @override
  String get pendingUploadProcessingStatus => 'Procesando';

  @override
  String get pendingUploadLegacyRecovery =>
      'Hay datos locales de una versión anterior sin propietario verificado. Se conservan sin enviar. Contacta con soporte para verificar su cuenta de origen y recuperarlos.';

  @override
  String get pendingSyncConflict =>
      'Hay cambios en conflicto. Tus datos pendientes se conservan. Revisa el entrenamiento y descarta expresamente las acciones antiguas antes de registrar el cambio elegido.';

  @override
  String get pendingSyncWaitsOwnVideo =>
      'Se enviará cuando se suba el vídeo de la última serie.';

  @override
  String get pendingSyncWaitsBehindVideo =>
      'Se enviará después de otro ejercicio de este entreno que espera su vídeo.';

  @override
  String get pendingSyncWaitsBehindDayVideo =>
      'Se enviará después de otra actividad de este día que espera un vídeo.';

  @override
  String pendingUploadsCountSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pendientes',
      one: '1 pendiente',
    );
    return '$_temp0';
  }

  @override
  String pendingUploadsErrorCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count con error',
      one: '1 con error',
    );
    return '$_temp0';
  }

  @override
  String get pendingUploadsNone => 'Nada pendiente';

  @override
  String get pendingUploadsKicker => 'En este móvil';

  @override
  String pendingUploadsHeroLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'subidas pendientes',
      one: 'subida pendiente',
    );
    return '$_temp0';
  }

  @override
  String get pendingUploadsSectionEvidence => 'Evidencias';

  @override
  String get pendingUploadsSectionSent => 'Enviadas';

  @override
  String get pendingUploadsEmptyFirst => 'Todo al día.';

  @override
  String get pendingUploadsEmptySecond => 'Sin subidas.';

  @override
  String get pendingUploadsEmptyBody =>
      'Cada archivo sigue en este móvil hasta que EXOM confirma que lo ha recibido.';

  @override
  String get pendingMediaVideo => 'Vídeo de feedback';

  @override
  String get pendingMediaImage => 'Imagen de feedback';

  @override
  String pendingUploadSendingBytes(int percent, String sent, String total) {
    return 'Enviando $percent % · $sent de $total MB';
  }

  @override
  String pendingUploadSendingKilobytes(int percent, String sent, String total) {
    return 'Enviando $percent % · $sent de $total KB';
  }

  @override
  String get pendingRetryFailed =>
      'No se pudo reintentar la subida. Tu evidencia se conserva.';

  @override
  String get pendingRetryRequested => 'Reintento solicitado.';

  @override
  String get pendingRetryNotStarted =>
      'No se pudo completar el reintento. Tus datos se conservan.';

  @override
  String get pendingDeleteIncomplete =>
      'No se completó la eliminación. Tus datos se conservan.';

  @override
  String get pendingDeleteDone => 'Evidencia eliminada.';

  @override
  String get pendingSyncDeleteDone => 'Acción eliminada.';

  @override
  String get progressPhotosTitle => 'Fotos de progreso';

  @override
  String get progressPhotosEntry => 'Fotos de progreso';

  @override
  String get progressPhotosLoading => 'Cargando fotos de progreso';

  @override
  String get progressPhotosLoadError =>
      'No se pudieron cargar las fotos de progreso';

  @override
  String get progressPhotosRetry => 'Reintentar';

  @override
  String get progressPhotosRecoveryError =>
      'No se pudo recuperar la foto seleccionada. Selecciónala de nuevo.';

  @override
  String get progressPhotosEmpty => 'Aún no hay sesiones de fotos de progreso';

  @override
  String get progressPhotosNewSession => 'Nueva sesión';

  @override
  String get progressPhotosCreateSession => 'Crear sesión incompleta';

  @override
  String get progressPhotosLoadMore => 'Cargar más';

  @override
  String get progressPhotosLoadingMore => 'Cargando más…';

  @override
  String get progressPhotosChooseSource => 'Elige el origen de la imagen';

  @override
  String get progressPhotosCamera => 'Cámara';

  @override
  String get progressPhotosGallery => 'Galería';

  @override
  String get progressPhotosFront => 'Frontal';

  @override
  String get progressPhotosLeft => 'Lateral izquierda';

  @override
  String get progressPhotosRight => 'Lateral derecha';

  @override
  String get progressPhotosBack => 'Espalda';

  @override
  String get progressPhotosComplete => 'Completa';

  @override
  String get progressPhotosIncomplete => 'Sesión incompleta';

  @override
  String get progressPhotosMissing => 'Pendiente';

  @override
  String progressPhotosAdd(String view) {
    return 'Añadir $view';
  }

  @override
  String progressPhotosReplace(String view) {
    return 'Sustituir $view';
  }

  @override
  String get progressPhotosAddShort => 'Añadir';

  @override
  String get progressPhotosReplaceShort => 'Sustituir';

  @override
  String get progressPhotosReplaceTitle => '¿Sustituir la foto activa?';

  @override
  String progressPhotosReplaceMessage(String view) {
    return 'La foto activa $view solo se sustituirá si sigue siendo la actual.';
  }

  @override
  String get progressPhotosReplaceConfirm => 'Sustituir';

  @override
  String get progressPhotosPending => 'Subida pendiente';

  @override
  String get progressPhotosSynchronizing => 'Sincronizando';

  @override
  String get progressPhotosConfirmed => 'Confirmada';

  @override
  String get progressPhotosConfirmedCleanup =>
      'Confirmada; limpiando la copia local';

  @override
  String get progressPhotosFailed =>
      'Falló la subida; se conserva la foto local';

  @override
  String get progressPhotosConflict =>
      'La sustitución requiere revisión; se conserva la foto local';

  @override
  String progressPhotosEnlarge(String view) {
    return 'Ampliar $view';
  }

  @override
  String get progressPhotosCloseImage => 'Cerrar imagen';

  @override
  String get progressPhotosCreateError => 'No se pudo crear la sesión de fotos';

  @override
  String get progressPhotosRefresh => 'Actualizar fotos de progreso';

  @override
  String get progressPhotosReviewReplacement => 'Revisar sustitución';

  @override
  String get progressPhotosRebaseTitle => '¿Usar la foto activa actual?';

  @override
  String get progressPhotosRebaseMessage =>
      'La foto local conservada sustituirá la foto activa actual solo si sigue siendo la actual. No se creará una nueva subida.';

  @override
  String get progressPhotosRebaseConfirm => 'Reasignar sustitución';

  @override
  String get progressPhotosDiscard => 'Descartar';

  @override
  String get progressPhotosDiscardTitle =>
      '¿Descartar la foto local conservada?';

  @override
  String get progressPhotosDiscardMessage =>
      'Se elimina permanentemente la foto local conservada y se detiene su subida. Esta acción no se puede deshacer.';

  @override
  String get progressPhotosDiscardConfirm => 'Descartar';

  @override
  String get progressPhotosHeadlineFirst => 'Mira atrás.';

  @override
  String get progressPhotosHeadlineSecond => 'Sigue adelante.';

  @override
  String progressPhotosLastSession(String date) {
    return 'Última sesión: $date';
  }

  @override
  String get progressPhotosEmptyFirst => 'Sin fotos.';

  @override
  String get progressPhotosEmptySecond => 'Todavía.';

  @override
  String progressPhotosRetryView(String view) {
    return 'Reintentar foto $view';
  }

  @override
  String progressPhotosDiscardView(String view) {
    return 'Descartar foto $view';
  }

  @override
  String progressPhotosSourceKicker(String view, String date) {
    return '$view · $date';
  }

  @override
  String get executionPrepareTitle => 'Prepárate';

  @override
  String get executionPrepareBody =>
      'El tiempo del ejercicio empieza al terminar la cuenta atrás.';

  @override
  String executionPrepareCountdown(int seconds) {
    return 'Empieza en $seconds segundos';
  }

  @override
  String get executionPrepareCancel => 'Cancelar';

  @override
  String get executionPrepareUnitSeconds => 's';

  @override
  String inputExample(String value) {
    return 'P. ej.: $value';
  }

  @override
  String get activeCircuitContextMissing =>
      'No se pudo abrir el circuito. Vuelve al entrenamiento e inténtalo de nuevo.';

  @override
  String get activeExerciseContextMissing =>
      'No se pudo abrir el ejercicio. Vuelve al entrenamiento e inténtalo de nuevo.';

  @override
  String get selectTrainingExecution =>
      'Selecciona una sesión de entrenamiento';

  @override
  String get recoverSavedExerciseDraft => 'Recuperar el borrador del ejercicio';

  @override
  String get restoreSavedSetsNewExecution =>
      'Recupera las series guardadas en una sesión nueva';

  @override
  String get newTrainingExecution => 'Nueva sesión';

  @override
  String trainingExecutionLabel(int number) {
    return 'Sesión $number';
  }

  @override
  String get quarantinedWorkoutNotice =>
      'En este dispositivo se conservan datos de un entrenamiento cuya cuenta o fecha se desconoce. No se pueden recuperar automáticamente. Contacta con soporte para recuperarlos.';

  @override
  String get notificationChannelName => 'Notificaciones de EXOM';

  @override
  String get bootstrapErrorMessage =>
      'No se pudo iniciar la app. Inténtalo de nuevo.';

  @override
  String get errorRequestFailed =>
      'No se pudo completar la solicitud. Inténtalo de nuevo.';

  @override
  String get errorBadRequest =>
      'Los datos enviados no son válidos. Revísalos e inténtalo de nuevo.';

  @override
  String get errorConflict =>
      'Los datos han cambiado desde otro lugar. Actualiza e inténtalo de nuevo.';

  @override
  String get errorRateLimited =>
      'Demasiados intentos. Espera un momento e inténtalo de nuevo.';

  @override
  String get errorSyncConflictReview =>
      'Hay cambios en conflicto que requieren tu revisión antes de sincronizar.';

  @override
  String get errorSyncVersionConflict =>
      'Tu progreso se modificó en otro dispositivo. Revisa los datos antes de continuar.';

  @override
  String get errorSyncHistoryAmbiguous =>
      'No se pudo determinar a qué entrenamiento pertenece este progreso. Tus datos se conservan para revisarlos.';

  @override
  String get errorSyncReceiptMissing =>
      'El servidor no confirmó el guardado. Tus datos se conservan; vuelve a intentarlo.';

  @override
  String get errorFeedbackDiscarded =>
      'El material adjunto se descartó antes de enviarse.';

  @override
  String get errorSyncFailed =>
      'No se pudo sincronizar. Tus datos se conservan en este dispositivo.';

  @override
  String get errorCompressionCancelled =>
      'La preparación del archivo se canceló.';

  @override
  String get errorCompressionInvalidInput =>
      'El archivo seleccionado no se puede procesar.';

  @override
  String get errorCompressionTimeout =>
      'La preparación del archivo tardó demasiado. Inténtalo de nuevo.';

  @override
  String get errorCompressionBusy =>
      'Ya se está preparando otro archivo. Espera a que termine.';

  @override
  String get errorCompressionFailed =>
      'No se pudo preparar el archivo. Inténtalo de nuevo.';

  @override
  String get errorUploadExpired => 'La subida caducó. Vuelve a intentarlo.';

  @override
  String get errorUploadObjectMissing =>
      'El archivo no llegó al servidor. Vuelve a subirlo.';

  @override
  String get errorFileMissing =>
      'El archivo ya no está en este móvil. Vuelve a grabarlo o elige otro.';

  @override
  String get errorLastSetVideoRequired => 'Falta el vídeo de la última serie.';

  @override
  String get errorLastSetFeedbackPending =>
      'El vídeo de la última serie aún no se ha confirmado.';

  @override
  String get errorLastSetFeedbackInvalid =>
      'El vídeo de la última serie no corresponde a esta sesión. Vuelve a grabarlo.';

  @override
  String get errorUploadSessionChanged =>
      'La cuenta cambió durante la subida. Inicia sesión con la cuenta original para continuar.';

  @override
  String get errorUploadOperationConflict =>
      'Hay otra subida en curso para este elemento. Inténtalo más tarde.';

  @override
  String get authOperationError =>
      'No se pudo completar la operación de la cuenta. Vuelve a intentarlo.';

  @override
  String get authUserDisabled =>
      'Tu cuenta ha sido dada de baja por un administrador. Contacta con tu entrenador.';

  @override
  String get authCredentialAlreadyInUse =>
      'Este acceso social ya está vinculado a otra cuenta. Inicia sesión con tu método original e inténtalo de nuevo.';

  @override
  String get authNoCurrentUser =>
      'No hemos podido mantener tu sesión para completar la vinculación. Vuelve a intentarlo.';

  @override
  String get authInvalidCredential =>
      'La credencial social ha caducado. Repite el proceso de vinculación.';

  @override
  String get homeLoadError =>
      'No se pudo cargar el resumen. Vuelve a intentarlo.';

  @override
  String get metricsDayLoading => 'Cargando el día…';

  @override
  String get metricsDayLoadError =>
      'No se pudieron cargar las métricas de este día';

  @override
  String get metricsSaveError =>
      'No se pudieron guardar las medidas. Vuelve a intentarlo.';

  @override
  String get feedbackOperationError =>
      'No se pudo completar la operación. Vuelve a intentarlo.';

  @override
  String get notificationsLoadError =>
      'No se pudieron cargar las notificaciones. Inténtalo de nuevo.';

  @override
  String get profileOperationError =>
      'No se pudo completar la operación del perfil. Inténtalo de nuevo.';

  @override
  String get profileHeadlineFirst => 'Mira atrás.';

  @override
  String get profileHeadlineSecond => 'Sigue adelante.';

  @override
  String profileStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Racha de $count días',
      one: 'Racha de 1 día',
    );
    return '$_temp0';
  }

  @override
  String get profileChangePhotoA11y => 'Cambiar foto de perfil';

  @override
  String get profileAvatarSending => 'Enviando foto de perfil';

  @override
  String profileWeightSince(String value) {
    return 'desde $value';
  }

  @override
  String profileGoalShare(String percent) {
    return '$percent del objetivo';
  }

  @override
  String profileGoalValue(String value) {
    return 'Objetivo: $value';
  }

  @override
  String get profileIndexMetrics => 'Actualizar peso y medidas';

  @override
  String get profileEmptyFirst => 'Sin datos';

  @override
  String get profileEmptySecond => 'todavía.';

  @override
  String profileMeasurementsUpdated(String date) {
    return 'Medidas · última actualización $date';
  }

  @override
  String get profileGoalSheetFirst => 'Objetivo';

  @override
  String get profileGoalSheetSecond => 'de masa muscular';

  @override
  String profileGoalLatest(String value) {
    return 'Última medición: $value';
  }

  @override
  String profileGoalDecrease(String step) {
    return 'Restar $step';
  }

  @override
  String profileGoalIncrease(String step) {
    return 'Sumar $step';
  }

  @override
  String get profileGoalInvalid => 'Introduce un objetivo mayor que 0.';

  @override
  String get profileGoalEditA11y => 'Editar objetivo de masa muscular';

  @override
  String get profileHoursUnit => 'h';

  @override
  String get recapSaveError =>
      'No se pudo guardar el resumen semanal. Inténtalo de nuevo.';

  @override
  String get recapLoadError =>
      'No se pudieron cargar los resúmenes semanales. Inténtalo de nuevo.';

  @override
  String get recapDetailLoadError =>
      'No se pudo cargar el resumen semanal. Inténtalo de nuevo.';

  @override
  String get activeExerciseSaveError =>
      'No se pudieron guardar los datos del ejercicio. Inténtalo de nuevo.';

  @override
  String get trainingProgressSaveError =>
      'No se pudo guardar el progreso del entrenamiento. Inténtalo de nuevo.';

  @override
  String get notificationChannelDescription =>
      'Alertas y recordatorios importantes de EXOM';

  @override
  String optionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opciones',
      one: '$count opción',
    );
    return '$_temp0';
  }

  @override
  String get chooseAnOption => 'Elige una opción';

  @override
  String get recapDetailTitle => 'Detalle del recap';

  @override
  String get recapDetailHeadlineFirst => 'Mira atrás.';

  @override
  String get recapDetailHeadlineSecond => 'Sigue adelante.';

  @override
  String recapReviewedOn(String date) {
    return 'Revisado el $date';
  }

  @override
  String get recapNewCoachComment => 'Nuevo comentario de tu entrenador';

  @override
  String get recapCoachCommentTitle => 'Comentario de tu entrenador';

  @override
  String get recapBadgeNew => 'Nuevo';

  @override
  String recapFeedbackSentOn(String date) {
    return 'Enviado el $date';
  }

  @override
  String get recapFeedbackPendingRead => 'Pendiente de lectura';

  @override
  String recapFeedbackReadOn(String date) {
    return 'Leído el $date';
  }

  @override
  String todayWithLabel(String label) {
    return 'Hoy: $label';
  }

  @override
  String get errorTitle => 'Error';

  @override
  String get completeLastSetOpenExercise =>
      'Abre el ejercicio para completar la última serie y adjuntar su vídeo.';

  @override
  String circuitSummary(int rounds, int exerciseCount) {
    String _temp0 = intl.Intl.pluralLogic(
      rounds,
      locale: localeName,
      other: '$rounds rondas',
      one: '$rounds ronda',
    );
    String _temp1 = intl.Intl.pluralLogic(
      exerciseCount,
      locale: localeName,
      other: '$exerciseCount ejercicios',
      one: '$exerciseCount ejercicio',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get registeredSetsToday => 'Series registradas hoy';

  @override
  String get editData => 'Editar datos';

  @override
  String get timerFinished => 'Tiempo finalizado';

  @override
  String timerNowAction(String action) {
    return 'Ahora: $action';
  }

  @override
  String get timerLogSetWhenDone => 'Registra la serie cuando termines.';

  @override
  String timerSegmentRemaining(String segment, String total) {
    return 'Tramo: $segment · Total restante: $total';
  }

  @override
  String timerNextAction(String action) {
    return 'Siguiente: $action';
  }

  @override
  String get timerRunning => 'En marcha';

  @override
  String get timerPaused => 'En pausa';

  @override
  String get timerReady => 'Preparado';

  @override
  String get timerPause => 'Pausar';

  @override
  String get timerResume => 'Reanudar';

  @override
  String get timerStart => 'Iniciar tiempo';

  @override
  String get timerReset => 'Reiniciar tiempo';

  @override
  String get recapSignInRequired => 'Inicia sesión para ver el recap.';

  @override
  String authMissingEmailForLink(String provider) {
    return 'No hemos podido identificar el correo de esta cuenta $provider. Inicia sesión con tu método actual y vuelve a intentarlo.';
  }

  @override
  String get authLinkRequestExpired =>
      'La solicitud de vinculación ha caducado. Vuelve a intentarlo.';

  @override
  String get activeExerciseOtherExecution =>
      'Hay un entrenamiento guardado que pertenece a otra sesión. Elige cuál conservar antes de continuar.';

  @override
  String get navTabChallengesA11y => 'Retos';

  @override
  String get navTabTrainingsA11y => 'Entrenar';

  @override
  String get navTabHomeA11y => 'Inicio';

  @override
  String get navTabDietsA11y => 'Dietas';

  @override
  String get navTabCalendarA11y => 'Calendario';

  @override
  String get navTabChallengesLabel => 'Retos';

  @override
  String get navTabTrainingsLabel => 'Entrenar';

  @override
  String get navTabHomeLabel => 'Inicio';

  @override
  String get navTabDietsLabel => 'Dietas';

  @override
  String get navTabCalendarLabel => 'Calendario';

  @override
  String get shellMenuTooltip => 'Menú';

  @override
  String get syncStatusSavedOnDevice => 'Guardada en este móvil';

  @override
  String get syncStatusPending => 'Pendiente de sincronizar';

  @override
  String get syncStatusSending => 'Enviando';

  @override
  String get syncStatusConfirmed => 'Confirmada';

  @override
  String get syncStatusFailed => 'No se pudo sincronizar';

  @override
  String get buttonBusyA11y => 'En curso';

  @override
  String get sheetBarrierA11y => 'Cerrar hoja';

  @override
  String get noticeUnreadA11y => 'No leído';

  @override
  String get homeStartSessionButton => 'Empezar sesión';

  @override
  String get homeContinueSessionButton => 'Continuar sesión';

  @override
  String get homeSessionDone => 'Hecha';

  @override
  String get homeSessionUnfinished => 'Sin terminar';

  @override
  String get homeRestDayTitle => 'Descanso';

  @override
  String get homeRestDayToday => 'Hoy no tienes entrenamiento asignado.';

  @override
  String get homeRestDayOther => 'Este día no tienes entrenamiento asignado.';

  @override
  String homeFactSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sesiones',
      one: '1 sesión',
    );
    return '$_temp0';
  }

  @override
  String homeFactExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ejercicios',
      one: '1 ejercicio',
    );
    return '$_temp0';
  }

  @override
  String homeFactExercisesProgress(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done de $total ejercicios',
      one: '$done de 1 ejercicio',
    );
    return '$_temp0';
  }

  @override
  String homeFactDuration(int minutes) {
    return '$minutes min aprox.';
  }

  @override
  String homeFactSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count series',
      one: '1 serie',
    );
    return '$_temp0';
  }

  @override
  String homeProgramWeek(int week) {
    return 'semana $week';
  }

  @override
  String homeProgramWeekDay(int week, int day) {
    return 'semana $week, día $day';
  }

  @override
  String homeMealsDone(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done de $total comidas hechas',
      one: '$done de 1 comida hecha',
    );
    return '$_temp0';
  }

  @override
  String homeRemainingKcal(String kcal) {
    return '$kcal kcal restantes';
  }

  @override
  String homeStreakRow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Racha de $count días',
      one: 'Racha de 1 día',
      zero: 'Sin racha activa',
    );
    return '$_temp0';
  }

  @override
  String homeWeekDayToday(String day) {
    return '$day, hoy';
  }

  @override
  String homeWeekDayDone(String day) {
    return '$day, sesión hecha';
  }

  @override
  String homeWeekDayPending(String day) {
    return '$day, sesión pendiente';
  }

  @override
  String homeWeekDayMissed(String day) {
    return '$day, sesión no hecha';
  }

  @override
  String get homeRestHeadlineFirst => 'Descanso.';

  @override
  String get homeRestHeadlineSecond => 'También cuenta.';

  @override
  String get homeNoPlanBody =>
      'Cuando lo haga, aquí verás la sesión de cada día.';

  @override
  String get homeOfflineSavedData => 'Sin conexión · datos guardados';

  @override
  String get homeWeekTitle => 'Tu semana';

  @override
  String homeWeekSessionsDone(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done de $total sesiones hechas',
      one: '$done de 1 sesión hecha',
    );
    return '$_temp0';
  }

  @override
  String homeWeekSessionsDoneFoot(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'sesiones hechas',
      one: 'sesión hecha',
    );
    return '$_temp0';
  }

  @override
  String get homeStreakRowFoot => 'Retos y logros';

  @override
  String homeStreakDaysUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'días',
      one: 'día',
    );
    return '$_temp0';
  }

  @override
  String homeFigureExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ejercicios',
      one: 'ejercicio',
    );
    return '$_temp0';
  }

  @override
  String homeFigureSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'series',
      one: 'serie',
    );
    return '$_temp0';
  }

  @override
  String get homeFigureMinutes => 'min aprox.';

  @override
  String get homeFigureMinutesLeft => 'min restantes';

  @override
  String get homeLoadingLabel => 'Cargando el resumen de hoy';

  @override
  String trainingDetailExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ejercicios',
      one: '1 ejercicio',
    );
    return '$_temp0';
  }

  @override
  String trainingDetailSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count series',
      one: '1 serie',
    );
    return '$_temp0';
  }

  @override
  String trainingDetailDuration(int minutes) {
    return '$minutes min aprox.';
  }

  @override
  String trainingDetailPrescription(int sets, String prescription, int rest) {
    return '$sets × $prescription · descanso $rest s';
  }

  @override
  String trainingDetailPrevious(String value) {
    return 'Anterior $value';
  }

  @override
  String trainingDetailReps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reps.',
      one: '1 rep.',
    );
    return '$_temp0';
  }

  @override
  String trainingDetailSetsProgress(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done de $total series',
      one: '$done de 1 serie',
    );
    return '$_temp0';
  }

  @override
  String trainingDetailToday(String value) {
    return 'Hoy $value';
  }

  @override
  String trainingDetailNextAction(String name) {
    return 'Siguiente: $name';
  }

  @override
  String get trainingDetailCompletionSavedPending =>
      'Guardada en este móvil · pendiente de sincronizar';

  @override
  String get trainingDetailSessionFinished => 'Terminada';

  @override
  String trainingDetailExercisesDone(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done de $total hechos',
      one: '$done de 1 hecho',
    );
    return '$_temp0';
  }

  @override
  String get trainingDetailProgressKicker => 'Progreso de la sesión';

  @override
  String trainingDetailSetsDoneOf(int done, int total) {
    return '$done de $total';
  }

  @override
  String trainingDetailSetsDoneLabel(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'series hechas',
      one: 'serie hecha',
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
      other: '$total ejercicios hechos',
      one: '1 ejercicio hecho',
    );
    String _temp1 = intl.Intl.pluralLogic(
      setsTotal,
      locale: localeName,
      other: '$setsTotal series hechas',
      one: '1 serie hecha',
    );
    return '$done de $_temp0, $setsDone de $_temp1';
  }

  @override
  String get activeExerciseCloseA11y => 'Cerrar ejercicio';

  @override
  String activeExercisePosition(int current, int total) {
    return 'Ejercicio $current de $total';
  }

  @override
  String activeExerciseSetOf(int current, int total) {
    return 'Serie $current de $total';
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
    return 'Objetivo: $target';
  }

  @override
  String activeExerciseYourWeight(String weight) {
    return 'Tu peso: $weight';
  }

  @override
  String get activeExerciseNoPrevious => 'Sin datos anteriores';

  @override
  String activeExerciseRestAfter(int seconds) {
    return 'Descanso después: $seconds s';
  }

  @override
  String get activeExerciseSetsA11y => 'Series del ejercicio';

  @override
  String get activeExerciseSetNow => 'Ahora';

  @override
  String get activeExerciseSetDone => 'Hecha';

  @override
  String activeExerciseSetChipDoneA11y(int setNumber, String value) {
    return 'Serie $setNumber: $value, guardada en este móvil';
  }

  @override
  String activeExerciseSetChipPendingVideoA11y(int setNumber, String value) {
    return 'Serie $setNumber: $value, pendiente de su vídeo';
  }

  @override
  String activeExerciseSetChipNowA11y(int setNumber) {
    return 'Serie $setNumber, ahora';
  }

  @override
  String activeExerciseSetChipNextA11y(int setNumber, String value) {
    return 'Serie $setNumber, $value';
  }

  @override
  String activeExerciseSetSavedStatus(int setNumber, String status) {
    return 'Serie $setNumber · $status';
  }

  @override
  String get activeExerciseTechniqueButton => 'Ver técnica';

  @override
  String get activeExerciseTechniqueClose => 'Cerrar';

  @override
  String get activeExerciseLogSetButton => 'Registrar serie';

  @override
  String activeExerciseRestNext(int setNumber, String target) {
    return 'Siguiente: Serie $setNumber · $target';
  }

  @override
  String activeExerciseRestNextWithWeight(
    int setNumber,
    String target,
    String weight,
  ) {
    return 'Siguiente: Serie $setNumber · $target · tu peso $weight';
  }

  @override
  String activeExerciseRestExtend(int seconds) {
    return '+$seconds s';
  }

  @override
  String get activeExerciseRestSkip => 'Saltar descanso';

  @override
  String activeExerciseRestRemainingA11y(String time) {
    return 'Descanso, quedan $time';
  }

  @override
  String get activeExerciseRestTenSecondsA11y =>
      'Quedan 10 segundos de descanso';

  @override
  String get activeExerciseRestFinishedA11y => 'Descanso terminado';

  @override
  String activeExerciseSetOfLine(int total) {
    return 'de $total.';
  }

  @override
  String get activeExerciseTargetCaption => 'objetivo de la serie';

  @override
  String get activeExerciseYourWeightLabel => 'Tu peso';

  @override
  String activeExerciseLastTimeA11y(String performance) {
    return 'Última vez: $performance';
  }

  @override
  String get activeExerciseRestHeadline => 'Descanso.';

  @override
  String activeExerciseRestThenSet(int setNumber) {
    return 'Después, serie $setNumber.';
  }

  @override
  String activeExerciseRestThenExercise(String exercise) {
    return 'Después, $exercise.';
  }

  @override
  String get activeExerciseRestExerciseDone => 'Ejercicio completado.';

  @override
  String get activeExerciseNextLabel => 'Siguiente';

  @override
  String get activeExerciseRestNextWeightLabel => 'tu peso';

  @override
  String setSheetExerciseKicker(String exercise) {
    return '$exercise · registrar';
  }

  @override
  String get lastSetVideoRemindMe => 'Recordármelo';

  @override
  String lastSetVideoSheetKicker(String exercise, int setNumber) {
    return '$exercise · serie $setNumber';
  }

  @override
  String lastSetVideoChosenSet(int setNumber, String performance) {
    return 'Serie $setNumber · $performance';
  }

  @override
  String get changeVideoA11y => 'Cambiar vídeo';

  @override
  String videoReadyWithDurationA11y(String duration) {
    return 'Vídeo preparado, duración $duration';
  }

  @override
  String setSheetObjective(String objective) {
    return 'Objetivo $objective';
  }

  @override
  String setSheetObjectiveWithPrevious(String objective, String previous) {
    return 'Objetivo $objective — Anterior $previous';
  }

  @override
  String setSheetSameAsPrevious(String value) {
    return 'Igual que la anterior · $value';
  }

  @override
  String get setSheetRepsLabel => 'Repeticiones';

  @override
  String get setSheetSecondsLabel => 'Segundos';

  @override
  String get setSheetWeightLabel => 'Peso';

  @override
  String get setSheetWeightKgA11y => 'Peso en kilos';

  @override
  String get setSheetWeightLbA11y => 'Peso en libras';

  @override
  String setSheetWeightHint(String step) {
    return 'pasos de $step · toca la cifra para escribir';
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
  String get setSheetRirFivePlusA11y => 'RIR 5 o más';

  @override
  String get setSheetRepsDecrement => 'Una repetición menos';

  @override
  String get setSheetRepsIncrement => 'Una repetición más';

  @override
  String setSheetSecondsDecrement(int step) {
    return '$step segundos menos';
  }

  @override
  String setSheetSecondsIncrement(int step) {
    return '$step segundos más';
  }

  @override
  String get setSheetMinutesDecrement => 'Un minuto menos';

  @override
  String get setSheetMinutesIncrement => 'Un minuto más';

  @override
  String setSheetWeightDecrement(String step) {
    return 'Restar $step';
  }

  @override
  String setSheetWeightIncrement(String step) {
    return 'Sumar $step';
  }

  @override
  String get setSheetSave => 'Guardar serie';

  @override
  String setInputNotANumber(String value, String example) {
    return 'No entiendo «$value». Escribe un número, por ejemplo $example';
  }

  @override
  String setInputWeightAmbiguous(String value, String example) {
    return '«$value» es ambiguo. Usa una sola coma decimal, por ejemplo $example';
  }

  @override
  String setInputTooManyDecimals(String example) {
    return 'Como máximo dos decimales, por ejemplo $example';
  }

  @override
  String setInputNotInteger(String example) {
    return 'Tiene que ser un número entero, por ejemplo $example';
  }

  @override
  String setInputAboveMax(String max) {
    return 'Máximo $max';
  }

  @override
  String get circuitCloseA11y => 'Cerrar circuito';

  @override
  String circuitRoundOf(int current, int total) {
    return 'Ronda $current de $total';
  }

  @override
  String exomStepOf(int step, int total) {
    return 'Paso $step de $total';
  }

  @override
  String exomChartSummary(int count, String last) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count puntos, último valor $last',
      one: '1 punto, último valor $last',
      zero: 'Sin datos',
    );
    return '$_temp0';
  }

  @override
  String get circuitThisRound => 'Esta ronda';

  @override
  String get circuitNotLogged => 'Sin registrar';

  @override
  String circuitRowDoneA11y(String name, String value) {
    return '$name: $value, guardada en este móvil';
  }

  @override
  String circuitRowNotLoggedA11y(String name) {
    return '$name: sin registrar';
  }

  @override
  String circuitRowNowA11y(String name) {
    return '$name: ahora';
  }

  @override
  String circuitRowNowWithTargetA11y(String name, String target) {
    return '$name: ahora, $target';
  }

  @override
  String circuitRowNextA11y(String name, String target) {
    return '$name: después, $target';
  }

  @override
  String circuitRowLaterA11y(String name) {
    return '$name: después';
  }

  @override
  String circuitRoundRestAfter(int seconds) {
    return 'Descanso de ronda después: $seconds s';
  }

  @override
  String get circuitEndsAfter => 'Al terminar: fin del circuito';

  @override
  String get circuitFinalRestTitle => 'Último descanso';

  @override
  String circuitRoundDone(int round) {
    return 'Ronda $round hecha';
  }

  @override
  String circuitNextExercise(String name, String target) {
    return 'Siguiente: $name · $target';
  }

  @override
  String circuitNextExerciseWithWeight(
    String name,
    String target,
    String weight,
  ) {
    return 'Siguiente: $name · $target · tu peso $weight';
  }

  @override
  String circuitNextRound(int round, String name) {
    return 'Siguiente: Ronda $round · $name';
  }

  @override
  String get circuitAfterRestEnd => 'Después: fin del circuito';

  @override
  String get circuitFinishButton => 'Terminar circuito';

  @override
  String get circuitReadyTitle => 'Todas las rondas hechas';

  @override
  String circuitSheetTitle(String name, int round) {
    return '$name · Ronda $round';
  }

  @override
  String circuitSavedStatus(String name, int round, String status) {
    return '$name, ronda $round · $status';
  }

  @override
  String circuitStepExercise(String name) {
    return '$name.';
  }

  @override
  String circuitStepPosition(int current, int total) {
    return 'Ejercicio $current de $total.';
  }

  @override
  String get circuitTargetLabel => 'Objetivo';

  @override
  String circuitTargetLabelWithRir(int rir) {
    return 'Objetivo · RIR $rir';
  }

  @override
  String get exerciseLastTimeLabel => 'Última vez';

  @override
  String circuitRoundLogged(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done de $total registrados',
      one: '$done de 1 registrado',
    );
    return '$_temp0';
  }

  @override
  String get circuitRowLater => 'Después';

  @override
  String get progressTitle => 'Progreso';

  @override
  String get progressSubtitle => 'Peso, medidas y fotos';

  @override
  String get progressHeadlineFirst => 'Mira atrás.';

  @override
  String get progressHeadlineSecond => 'Sigue adelante.';

  @override
  String get progressLatestMeasures => 'Últimas medidas';

  @override
  String get progressAddMeasure => 'Añadir medida';

  @override
  String progressOnDate(String date) {
    return 'el $date';
  }

  @override
  String progressDeltaLess(String amount, String period) {
    return '$amount menos en $period';
  }

  @override
  String progressDeltaMore(String amount, String period) {
    return '$amount más en $period';
  }

  @override
  String progressDeltaSame(String period) {
    return 'Sin cambios en $period';
  }

  @override
  String progressPeriodWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semanas',
      one: '1 semana',
    );
    return '$_temp0';
  }

  @override
  String progressPeriodDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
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
    return 'Peso del $from al $to: de $start a $end';
  }

  @override
  String get progressChartEmpty =>
      'Registra al menos dos pesos para ver la gráfica.';

  @override
  String get progressWeightEmpty => 'Aún no has registrado tu peso.';

  @override
  String get progressMeasuresEmpty => 'Aún no hay medidas registradas.';

  @override
  String progressMeasureSide(String measure, String side) {
    return '$measure · $side';
  }

  @override
  String get progressLoading => 'Cargando tu progreso';

  @override
  String get progressHistoryError => 'No se pudo cargar tu progreso.';

  @override
  String get progressHistoryOffline =>
      'Sin conexión. Conéctate para ver tu progreso.';

  @override
  String get progressCachedBanner => 'Sin conexión · datos guardados';

  @override
  String get progressLatestUnavailableOffline =>
      'Las medidas de tu último registro no están disponibles sin conexión.';

  @override
  String get progressLatestUnavailableError =>
      'No se han podido cargar las medidas de tu último registro.';

  @override
  String get noticesScreenTitle => 'Avisos';

  @override
  String get noticesEmptyFirst => 'Todo';

  @override
  String get noticesEmptySecond => 'al día.';

  @override
  String get noticeTimeNow => 'ahora';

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
  String get noticesUnreadHero => 'sin leer';

  @override
  String get noticesAllCaughtUp => 'Todo al día';

  @override
  String get noticesGroupToday => 'Hoy';

  @override
  String get noticesGroupThisWeek => 'Esta semana';

  @override
  String get noticesGroupEarlier => 'Anteriores';

  @override
  String get videoPlayerPause => 'Pausar';

  @override
  String get videoPlayerPlay => 'Reproducir';

  @override
  String get videoPlayerProgress => 'Progreso del vídeo';

  @override
  String get videoPlayerRewind5 => 'Retroceder 5 s';

  @override
  String get videoPlayerForward5 => 'Avanzar 5 s';

  @override
  String calendarMonthTitleLabel(String month) {
    return '$month, elegir mes y año';
  }

  @override
  String get calendarHeroTrainingFirst => 'Tu mes,';

  @override
  String get calendarHeroTrainingSecond => 'organizado.';

  @override
  String get calendarHeroTrainingFoot => 'sesiones hechas';

  @override
  String get calendarHeroDietFirst => 'Tu comida.';

  @override
  String get calendarHeroDietSecond => 'Sin improvisar.';

  @override
  String get calendarHeroDietFoot => 'comidas esta semana';

  @override
  String get calendarHeroNoSessions => 'sesiones';

  @override
  String calendarHeroNoSessionsFoot(String year) {
    return '$year · sin sesiones programadas';
  }

  @override
  String calendarWeekTrainings(String done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total entrenos',
      one: '$total entreno',
    );
    return '$done de $_temp0 esta semana';
  }

  @override
  String get calendarEmptyMonthFirst => 'Sin actividades';

  @override
  String get calendarEmptyMonthSecond => 'este mes.';

  @override
  String get calendarOfflineFirst => 'Sin conexión.';

  @override
  String get calendarOfflineSecond => 'No se ha perdido nada.';

  @override
  String get calendarOfflineMessage =>
      'Sin conexión. No se ha podido cargar el calendario.';

  @override
  String get calendarRestDayFacts => 'Sin entrenamiento asignado.';

  @override
  String calendarActiveChallengesToday(int count, String figure) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$figure retos activos hoy',
      one: '$figure reto activo hoy',
    );
    return '$_temp0';
  }

  @override
  String calendarDayWithChallenge(String day) {
    return '$day, con reto';
  }

  @override
  String calendarDayDietDone(String day) {
    return '$day, dieta completada';
  }

  @override
  String calendarDayDietPending(String day) {
    return '$day, dieta pendiente';
  }

  @override
  String calendarDayDietMissed(String day) {
    return '$day, dieta sin completar';
  }

  @override
  String get calendarMonthPickerKicker => 'Elige mes y año';

  @override
  String get calendarPreviousYear => 'Año anterior';

  @override
  String get calendarNextYear => 'Año siguiente';

  @override
  String get calendarExportPeriodKicker => 'Dietas · calendario';

  @override
  String get calendarExportPeriodFirst => 'Elige';

  @override
  String get calendarExportPeriodSecond => 'un periodo';

  @override
  String get calendarExportFormatFirst => '¿Qué quieres';

  @override
  String get calendarExportFormatSecond => 'exportar?';

  @override
  String get dietHeadlineFirst => 'Tu comida.';

  @override
  String get dietHeadlineSecond => 'Sin improvisar.';

  @override
  String get dietEmptyHeadlineFirst => 'Sin plan.';

  @override
  String get dietEmptyHeadlineSecond => 'Por ahora.';

  @override
  String get dietLeftKicker => 'Te quedan';

  @override
  String dietOfTotalKcal(int total) {
    return 'de $total kcal';
  }

  @override
  String get mealOptionsLabel => 'Opciones';

  @override
  String get mealDoneStatus => 'Hecha';

  @override
  String get feedbackUploadPreparingBody =>
      'Se guarda en este móvil antes de enviarse.';

  @override
  String get feedbackUploadProcessingTitle => 'Enviado · procesando en EXOM';

  @override
  String get feedbackUploadProcessingBody =>
      'Aún no está confirmada. Puedes cerrar la app.';

  @override
  String get feedbackUploadConfirmedBody => 'Tu entrenador ya puede revisarlo.';

  @override
  String get feedbackUploadFailedTitle => 'No se pudo enviar.';

  @override
  String get feedbackUploadKeptBody =>
      'Tu evidencia se conserva en este móvil.';

  @override
  String get feedbackUploadOfflineBody =>
      'Se enviará cuando vuelva la conexión.';

  @override
  String get feedbackEmptyFirst => 'Sin feedback.';

  @override
  String get feedbackEmptySecond => 'Todavía.';

  @override
  String get feedbackQuestionType => 'Tipo de evidencia';

  @override
  String get feedbackQuestionFile => 'Archivo';

  @override
  String get feedbackChooseFile => 'Elegir archivo';

  @override
  String get feedbackRemoveFile => 'Quitar';

  @override
  String get recapListHeadlineFirst => 'Tu semana.';

  @override
  String get recapListHeadlineSecond => 'También cuenta.';

  @override
  String recapListWeekSubtitle(String start, String end) {
    return 'Semana del $start al $end';
  }

  @override
  String recapListNewCommentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'comentarios nuevos de tu entrenador',
      one: 'comentario nuevo de tu entrenador',
    );
    return '$_temp0';
  }

  @override
  String get recapListNotRated => 'Sin valorar';

  @override
  String get coachNameMoi => 'Moi';

  @override
  String get recapListEmptyHeadlineFirst => 'Sin recaps.';

  @override
  String get recapListEmptyHeadlineSecond => 'Todavía.';

  @override
  String get recapListEmptyCoachText =>
      'Cuéntame cómo ha ido tu semana en cinco pasos.';

  @override
  String get recapListErrorHeadlineFirst => 'Algo ha fallado';

  @override
  String get recapListErrorHeadlineSecond => 'con el recap.';

  @override
  String recapStepKicker(int step, int total) {
    return 'Recap semanal · paso $step de $total';
  }

  @override
  String get recapStepTrainingFirst => 'Entreno.';

  @override
  String get recapStepTrainingSecond => 'Cómo ha ido.';

  @override
  String get recapStepNutritionFirst => 'Nutrición.';

  @override
  String get recapStepNutritionSecond => 'Tu semana cuenta.';

  @override
  String get recapStepRecoveryFirst => 'Recuperación.';

  @override
  String get recapStepRecoverySecond => 'Cómo estás.';

  @override
  String get recapStepGeneralFirst => 'General.';

  @override
  String get recapStepGeneralSecond => 'Cómo te sientes.';

  @override
  String get recapStepImprovementFirst => 'Mejora.';

  @override
  String get recapStepImprovementSecond => 'Tu opinión cuenta.';

  @override
  String get recapStepTrainingCoach =>
      'Dime cómo han ido tus entrenos esta semana.';

  @override
  String get recapStepNutritionCoach => 'Cuéntame cómo has comido esta semana.';

  @override
  String get recapStepRecoveryCoach =>
      'Dime cómo has descansado y si has notado alguna molestia.';

  @override
  String get recapStepGeneralCoach =>
      'Cuéntame cómo te has sentido en general esta semana.';

  @override
  String get recapStepImprovementCoach =>
      'Dime qué mejorarías del servicio y de la app.';

  @override
  String get recapStartHeadlineFirst => 'Tu semana.';

  @override
  String get recapStartHeadlineSecond => 'En cinco pasos.';

  @override
  String get recapSaveDraft => 'Guardar borrador';

  @override
  String get recapNextStep => 'Siguiente';

  @override
  String recapZonesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zonas',
      one: '$count zona',
    );
    return '$_temp0';
  }

  @override
  String recapZonesMore(int count) {
    return '+$count más';
  }

  @override
  String get recapZonesNone => 'Sin zonas marcadas';

  @override
  String recapZonesSemantics(int count, String zones) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zonas',
      one: '$count zona',
    );
    return '$_temp0: $zones';
  }

  @override
  String get recapImprovement => 'Mejora';

  @override
  String get recapSentTitleFirst => 'Recap';

  @override
  String get recapSentTitleSecond => 'enviado.';

  @override
  String get recapSentCoach =>
      'Gracias por contármelo. Lo reviso y te dejo mi comentario en tu recap.';

  @override
  String get recapBackToRecaps => 'Volver a recaps';

  @override
  String get recapSentClose => 'Cerrar';

  @override
  String get trainingMilestoneTitle => 'Sesión hecha.';

  @override
  String trainingMilestoneName(String name) {
    return '$name.';
  }

  @override
  String get trainingMilestoneBackHome => 'Volver a Inicio';

  @override
  String get exerciseSheetFeedbackHint => 'Opcional · sobre este ejercicio';

  @override
  String exerciseSheetWatchVideo(String name) {
    return 'Ver vídeo de $name';
  }

  @override
  String exerciseSheetWeightUsed(String weight) {
    return 'Peso usado: $weight';
  }
}
