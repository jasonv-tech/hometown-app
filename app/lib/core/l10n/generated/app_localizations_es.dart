// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Hometown Workforce';

  @override
  String get threadAcceptTimeGeneric => 'Sí, me funciona.';

  @override
  String threadAcceptTimeAt(String time) {
    return 'Sí, $time me funciona.';
  }

  @override
  String get invoicePdfColDescription => 'Descripción';

  @override
  String get invoicePdfColQty => 'Cant.';

  @override
  String get invoicePdfColUnit => 'Unitario';

  @override
  String get invoicePdfColAmount => 'Importe';

  @override
  String discoverBookPrompt(String service) {
    return 'Quiero reservar: $service';
  }

  @override
  String contractorBookPrompt(String name) {
    return 'Quiero reservar a $name para un servicio';
  }

  @override
  String searchSeedHelpWith(String category) {
    return 'Necesito ayuda con $category';
  }

  @override
  String get navToday => 'Hoy';

  @override
  String get navMessages => 'Mensajes';

  @override
  String get navSocial => 'Social';

  @override
  String get navHome => 'Inicio';

  @override
  String get navSearch => 'Buscar';

  @override
  String get navSchedule => 'Agenda';

  @override
  String get navProjects => 'Proyectos';

  @override
  String get commonContinue => 'Continuar';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get calendarPersonalEvent => 'Personal';

  @override
  String get calendarPersonalTitle => 'Cita personal';

  @override
  String get calendarPersonalHint => 'Dentista, partido, comida...';

  @override
  String get calendarAddPersonal => 'Agregar al calendario';

  @override
  String get calendarBlockTimeOff => 'Bloquear este horario';

  @override
  String get calendarPersonalAdded => 'Agregado a tu calendario';

  @override
  String get calendarPersonalRemoved => 'Eliminado';

  @override
  String get calendarLegendActive => 'Agendado';

  @override
  String get calendarLegendDone => 'Hecho';

  @override
  String get calendarLegendPersonal => 'Personal';

  @override
  String get calendarLegendUnavailable => 'No disponible';

  @override
  String get prospectsTitle => 'Buscar contratistas';

  @override
  String get prospectsFind => 'Buscar';

  @override
  String get prospectsMyList => 'Mi lista';

  @override
  String get prospectsTrade => 'Oficio';

  @override
  String get prospectsTradeHint => 'Techador, plomero...';

  @override
  String get prospectsWhere => 'Ciudad o ZIP';

  @override
  String get prospectsWhereHint => '39501';

  @override
  String get prospectsSearch => 'Buscar';

  @override
  String get prospectsIntroTitle => 'Encuentra pros cerca';

  @override
  String get prospectsIntroBody =>
      'Busca un oficio y un lugar para ver negocios locales, y lleva el seguimiento: a quién llamaste, quién dijo que sí y quién que no.';

  @override
  String get prospectsNoResults => 'No encontramos nada ahí';

  @override
  String get prospectsNoResultsBody =>
      'Prueba con otro oficio o una ciudad cercana.';

  @override
  String get prospectsAll => 'Todos';

  @override
  String get prospectsEmptyTitle => 'Tu lista está vacía';

  @override
  String get prospectsEmptyBody =>
      'Guarda negocios desde una búsqueda y aparecen aquí.';

  @override
  String get prospectSaved => 'Agregado a tu lista';

  @override
  String get prospectOnList => 'En tu lista';

  @override
  String get prospectAddToList => 'Agregar';

  @override
  String get prospectAddNote => 'Agregar nota';

  @override
  String get prospectNoteLabel => 'Nota';

  @override
  String get prospectNoteHint => 'Dejé mensaje, llamar el martes...';

  @override
  String get prospectWebsite => 'Sitio web';

  @override
  String get prospectAlreadyKnown => 'Ya es contacto';

  @override
  String get prospectStatusToContact => 'Por contactar';

  @override
  String get prospectStatusContacted => 'Contactado';

  @override
  String get prospectStatusYes => 'Dijo que sí';

  @override
  String get prospectStatusNo => 'Dijo que no';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonShow => 'Mostrar';

  @override
  String get commonHide => 'Ocultar';

  @override
  String get fieldRequired => 'Obligatorio';

  @override
  String get fieldInvalidEmail => 'Ingresa un correo válido';

  @override
  String get fieldInvalidPhone => 'Ingresa un teléfono válido';

  @override
  String get fieldMustBePositive => 'Ingresa un monto mayor a 0';

  @override
  String get fieldPriceRange => 'El máximo debe ser mayor que el mínimo';

  @override
  String get fieldTooShort => 'Demasiado corto';

  @override
  String get commonNext => 'Siguiente';

  @override
  String get commonBack => 'Atrás';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get commonDone => 'Listo';

  @override
  String get commonSkip => 'Omitir por ahora';

  @override
  String get commonClose => 'Cerrar';

  @override
  String get notifPermissionOffBanner =>
      'Las notificaciones están apagadas. No sabrás de nuevos trabajos ni respuestas.';

  @override
  String get notifPermissionOffAction => 'Activar';

  @override
  String get offlineBanner =>
      'Sin conexión. Los cambios se sincronizarán al reconectar.';

  @override
  String get syncQueued => 'En cola. Se enviará al reconectar.';

  @override
  String get syncSynced => 'Todo guardado';

  @override
  String get syncSheetTitlePending => 'Guardando tus cambios';

  @override
  String get syncSheetBodySynced =>
      'Todo está respaldado en la nube. Puedes trabajar sin conexión y tus cambios se sincronizan solos cuando vuelves a tener internet.';

  @override
  String syncSheetBodyPending(int count) {
    return 'Tienes $count cambio(s) esperando subir. Se sincronizarán solos, o puedes sincronizar ahora.';
  }

  @override
  String get syncSheetSyncNow => 'Sincronizar ahora';

  @override
  String get syncSheetTitleFailed => 'Algunos cambios necesitan atención';

  @override
  String syncSheetBodyFailed(int count) {
    return '$count cambio(s) no pudieron subir a la nube. Siguen guardados en este teléfono. Reintenta para enviarlos de nuevo.';
  }

  @override
  String get syncSheetRetryFailed => 'Reintentar cambios fallidos';

  @override
  String syncFailed(int count) {
    return '$count con error';
  }

  @override
  String syncPending(int count) {
    return '$count pendientes';
  }

  @override
  String get onboardingTitle =>
      'La caja de herramientas de bolsillo para servicios del hogar.';

  @override
  String get onboardingSubtitle =>
      'Cotiza con una foto. Maneja clientes sin conexión. Consigue más trabajos.';

  @override
  String get onboardingGetStarted => 'Empezar';

  @override
  String get availabilityTitle => 'Disponibilidad';

  @override
  String get availabilitySubtitle =>
      'Define los días y horas que trabajas. Los clientes solo podrán reservar dentro de estos.';

  @override
  String get availabilityWorkDays => 'Días laborales';

  @override
  String get availabilityHours => 'Horario';

  @override
  String get availabilityAddHours => 'Agregar horario';

  @override
  String get availabilityVacation => 'Días libres';

  @override
  String get availabilityAddVacation => 'Agregar día libre';

  @override
  String get availabilityNoVacation => 'Sin días libres programados';

  @override
  String get availabilitySaved => 'Disponibilidad guardada';

  @override
  String get availabilityOutsideHours => 'Fuera de horario';

  @override
  String get availabilityWeekly => 'Horario semanal';

  @override
  String get availabilityWeeklyHint =>
      'Toca un día para definir sus horas. Cada día puede ser distinto.';

  @override
  String get availabilityDayOff => 'Libre';

  @override
  String get availabilityAddRange => 'Agregar rango de horas';

  @override
  String get availabilityTimeOff => 'Tiempo no disponible';

  @override
  String get availabilityTimeOffHint =>
      'Bloquea fechas u horas puntuales sin tomar el día libre completo.';

  @override
  String get availabilityAddTimeOff => 'Bloquear tiempo';

  @override
  String get availabilityAllDay => 'Todo el día';

  @override
  String get availabilityNoTimeOff => 'Sin tiempo bloqueado';

  @override
  String get availabilityCopyToAll => 'Copiar a todos los días laborales';

  @override
  String get availabilityVacationHint =>
      'Bloquea días completos, por ejemplo un viaje de una fecha a otra.';

  @override
  String get availabilityAddVacationRange => 'Agregar días libres';

  @override
  String availabilityVacationRange(Object from, Object to) {
    return '$from – $to';
  }

  @override
  String availabilityHoursSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rangos',
      one: '1 rango',
      zero: 'Libre',
    );
    return '$_temp0';
  }

  @override
  String get calendarMonth => 'Mes';

  @override
  String get calendarWeek => 'Semana';

  @override
  String get calendarDay => 'Día';

  @override
  String get availabilityFrom => 'Desde';

  @override
  String get availabilityTo => 'Hasta';

  @override
  String get availabilitySetupTitle => 'Configura tu disponibilidad';

  @override
  String get availabilitySetupBody =>
      'Dile a los clientes cuándo trabajas para que las reservas caigan en el horario correcto.';

  @override
  String get availabilitySetupCta => 'Configurar';

  @override
  String get dayMon => 'Lun';

  @override
  String get dayTue => 'Mar';

  @override
  String get dayWed => 'Mié';

  @override
  String get dayThu => 'Jue';

  @override
  String get dayFri => 'Vie';

  @override
  String get daySat => 'Sáb';

  @override
  String get daySun => 'Dom';

  @override
  String get onboardingAddTrade => 'Agregar otro oficio';

  @override
  String get onboardingTradeHint => 'ej. Lavado a presión';

  @override
  String get commonAdd => 'Agregar';

  @override
  String get tourSeeFeatures => 'Mira lo que hace';

  @override
  String get tourSkip => 'Saltar';

  @override
  String get tourNext => 'Siguiente';

  @override
  String get tourStart => 'Vamos';

  @override
  String get tourPhotoTitle => 'Cotiza desde una foto';

  @override
  String get tourPhotoBody =>
      'Toma una foto del trabajo y obtén un estimado de mano de obra y una lista de materiales con precios en segundos.';

  @override
  String get tourSmsTitle => 'Contesta a tus clientes por ti';

  @override
  String get tourSmsBody =>
      'Tu línea de negocio responde a los clientes automáticamente, agenda trabajos y mantiene todo en una sola bandeja.';

  @override
  String get tourMaterialsTitle => 'Precios de material en vivo';

  @override
  String get tourMaterialsBody =>
      'Precios reales de proveedores locales, añadidos a tu cotización con tu margen aplicado.';

  @override
  String get tourScheduleTitle => 'Tu semana, organizada';

  @override
  String get tourScheduleBody =>
      'Un calendario inteligente que se llena solo, con recordatorios y avisos de \'voy en camino\'.';

  @override
  String get tourProMessengerTitle => 'Un mensajero que maneja tu negocio';

  @override
  String get tourProMessengerBody =>
      'Se ve como la app de mensajes que ya usas, pero cada conversación se vuelve un trabajo y un cliente organizados. Todo tu negocio en una bandeja conocida, sin capturar datos a mano.';

  @override
  String get tourProScheduleTitle => 'Tus horas, tu tarifa';

  @override
  String get tourProScheduleBody =>
      'Define una sola vez los días que trabajas y cuánto cobras. Después, los trabajos se agendan solos dentro de tus reglas y nunca fuera de ellas.';

  @override
  String get tourProTextToJobTitle =>
      'Un texto se vuelve un trabajo con precio';

  @override
  String get tourProTextToJobBody =>
      'Pega el mensaje del cliente y se llenan el servicio, el nombre, la dirección, el teléfono y la fecha. Luego te sugiere un precio justo y puede armar una cotización completa con materiales. El trabajo cae en tu calendario mientras sigues en la escalera.';

  @override
  String get tourProBusinessLineTitle => 'Tu propia línea de negocio';

  @override
  String get tourProBusinessLineBody =>
      'Recibe un número real al que los clientes pueden escribir. Responde como tú, da seguimiento y agenda el trabajo, incluso mientras trabajas. Entra cuando quieras y se hace a un lado.';

  @override
  String get tourProEstimateTitle =>
      'De foto a cotización, de cotización a factura';

  @override
  String get tourProEstimateBody =>
      'Toma una foto y obtén una lista organizada de materiales con precios actuales, mano de obra y un precio justo con IA. El cliente ve un solo total limpio; convierte la cotización en factura con un toque. Trabajos, cotizaciones, facturas y clientes quedan enlazados.';

  @override
  String get tourProReferTitle => 'Pasa trabajos a un pro cercano';

  @override
  String get tourProReferBody =>
      '¿No puedes tomar un trabajo? Pásalo a un pro de confianza de tu zona con un toque. Eres parte de un equipo local que se cuida entre sí, no estás solo.';

  @override
  String get tourConsumerEstimateTitle => 'Toma una foto, recibe un precio';

  @override
  String get tourConsumerEstimateBody =>
      'Envía una foto o unas palabras de lo que necesitas y recibe un precio justo, además de horarios que puedes elegir. Sin llamadas eternas ni esperar a que te devuelvan la llamada.';

  @override
  String get tourConsumerBrowseTitle => 'Míralo hecho, resérvalo';

  @override
  String get tourConsumerBrowseBody =>
      'Explora trabajos reales de antes y después de pros cerca de ti, señala uno, di \'esto es lo que quiero\' y resérvalo con un solo toque.';

  @override
  String get referJobAction => 'Referir este trabajo';

  @override
  String get referJobSearchHint => 'Busca cualquier pro de Hometown por nombre';

  @override
  String get referJobSearchNone => 'Todavía no hay un pro con ese nombre.';

  @override
  String get referJobFavorite => 'Agregar a favoritos';

  @override
  String get referJobUnfavorite => 'Quitar de favoritos';

  @override
  String get referJobTitle => 'Referir a un pro cercano';

  @override
  String get referJobSubtitle =>
      '¿No puedes tomarlo? Pásalo a un pro de confianza de tu zona.';

  @override
  String get referJobButton => 'Referir trabajo';

  @override
  String get referJobEmpty => 'Todavía no hay pros dados de alta cerca de ti.';

  @override
  String get referToStaff => 'Que el equipo de Hometown busque a alguien';

  @override
  String get referToStaffDone =>
      'Listo. El equipo buscará a alguien y te avisa.';

  @override
  String referJobDone(String name) {
    return 'Referido a $name.';
  }

  @override
  String referJobRating(String rating) {
    return '$rating★';
  }

  @override
  String get discoverTitle => 'Antes y después';

  @override
  String get discoverSubtitle =>
      'Trabajos reales de pros cerca de ti y de todo el país.';

  @override
  String get discoverAllCategories => 'Todas las categorías';

  @override
  String get discoverScopeNational => 'Todo el país';

  @override
  String get discoverScopeLocal => 'Cerca de mí';

  @override
  String get discoverBefore => 'Antes';

  @override
  String get discoverAfter => 'Después';

  @override
  String get discoverBookNow => 'Reservar ya';

  @override
  String get discoverEmpty =>
      'Aún no hay trabajos de antes y después aquí. Prueba otra categoría o cambia a todo el país.';

  @override
  String get discoverBookingStarted =>
      'Reserva iniciada: elige una hora en el chat.';

  @override
  String get discoverDragToCompare => 'Arrastra para comparar';

  @override
  String get discoverGallery => 'Galería';

  @override
  String get discoverViewPro => 'Ver pro';

  @override
  String discoverPhotoCount(int index, int total) {
    return '$index de $total';
  }

  @override
  String discoverByPro(String name) {
    return 'por $name';
  }

  @override
  String get onboardingAvailabilityTitle => 'Configura tu disponibilidad';

  @override
  String get onboardingAvailabilityBody =>
      'Dile a los clientes cuándo trabajas para que las reservas caigan en el horario correcto. Puedes cambiarlo cuando quieras.';

  @override
  String get onboardingAvailabilitySet => 'Configurar mis horarios';

  @override
  String get onboardingAvailabilityDone => 'Horarios guardados';

  @override
  String get onboardingSkipForNow => 'Omitir por ahora';

  @override
  String get onboardingHaveAccount => 'Ya tengo una cuenta';

  @override
  String get onboardingRoleQuestion => '¿Qué te trae por aquí?';

  @override
  String get onboardingRoleContractor => 'Trabajo en servicios del hogar';

  @override
  String get onboardingRoleContractorSub =>
      'Plomería, limpieza, jardinería y más';

  @override
  String get onboardingRoleConsumer => 'Quiero contratar a alguien';

  @override
  String get onboardingRoleConsumerSub =>
      'Encuentra un pro verificado cerca de ti';

  @override
  String get onboardingSwitchLater => 'Puedes cambiarlo después.';

  @override
  String get onboardingHourlyTitle => '¿Cuánto cobras?';

  @override
  String get onboardingHourlySub =>
      'Esto calcula el costo de mano de obra en tus estimados. Cámbialo cuando quieras.';

  @override
  String get onboardingHourlyPerHour => 'por hora';

  @override
  String get onboardingFinishTitle => 'Todo listo.';

  @override
  String get onboardingFinishSub =>
      'Todo se guarda en este teléfono. Inicia sesión cuando quieras para sincronizar entre dispositivos.';

  @override
  String get onboardingOpenApp => 'Abrir la app';

  @override
  String get onboardingValuePhoto => 'Cotiza con una foto en segundos';

  @override
  String get onboardingValueOffline => 'Funciona sin conexión, sin cuenta';

  @override
  String get onboardingValueScheduling =>
      'Agenda inteligente que llena tu calendario';

  @override
  String dashGreeting(String name) {
    return 'Hola, $name';
  }

  @override
  String get dashHelloThere => 'Hola';

  @override
  String get dashQuickActions => 'Acciones rápidas';

  @override
  String get dashSendText => 'Enviar texto';

  @override
  String get qaSendText => 'Enviar texto';

  @override
  String get welcomeActionsTitle => 'Terminemos de configurar';

  @override
  String get welcomeActionsSubtitle =>
      'Un par de cosas rápidas para que los clientes te encuentren y agenden.';

  @override
  String get welcomeActionsDoNow => 'Hacerlo ahora';

  @override
  String get welcomeActionsRemindLater => 'Recordar después';

  @override
  String get welcomeActionsNotNow => 'Ahora no';

  @override
  String get pendingVerificationTitle => 'Verifícate';

  @override
  String get pendingVerificationBody =>
      'Verifica tu cuenta para que los clientes te contraten y otros pros te envíen trabajo.';

  @override
  String get pendingProfileTitle => 'Completa tu perfil';

  @override
  String get pendingProfileBody =>
      'Agrega los datos que faltan para que tu perfil sea público y puedas cobrar.';

  @override
  String get pendingAvailabilityTitle => 'Configura tu disponibilidad';

  @override
  String get pendingAvailabilityBody =>
      'Dinos los días y horas que trabajas para que los clientes agenden a la hora correcta.';

  @override
  String get dashTextToJobTitle => 'Convierte un mensaje en trabajo';

  @override
  String get dashTextToJobHint =>
      'Pega el mensaje de tu cliente y el trabajo y el precio se llenan solos.';

  @override
  String get dashTextToJobCta => 'Crear trabajo';

  @override
  String get dashFinishSetup => 'Termina de configurar';

  @override
  String get dashWeekAhead => 'La semana';

  @override
  String get dashThisWeek => 'Esta semana';

  @override
  String get dashNearYou => 'Cerca de ti';

  @override
  String get dashSignInToSync =>
      'Inicia sesión para sincronizar entre dispositivos';

  @override
  String get dashFocusTitle => 'Enfoque de hoy';

  @override
  String get dashHeroEstimated => 'Estimado próximo';

  @override
  String get dashHeroJobsToday => 'Trabajos hoy';

  @override
  String get dashHeroJobsUpcoming => 'Trabajos próximos';

  @override
  String get dashHeroApproved => 'Aprobados';

  @override
  String dashHeroApprovedJobs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trabajos agendados',
      one: '1 trabajo agendado',
      zero: 'Sin trabajos agendados',
    );
    return '$_temp0';
  }

  @override
  String get dashHeroPending => 'Pendientes';

  @override
  String dashHeroPendingJobs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esperando fecha',
      one: '1 esperando fecha',
      zero: 'Nada esperando',
    );
    return '$_temp0';
  }

  @override
  String get qaNewJobLong => 'Nuevo trabajo';

  @override
  String get qaSendTextSub => 'Escríbele a un cliente';

  @override
  String get qaNewJobSub => 'Registra y cotiza';

  @override
  String get qaMileageShort => 'Millaje';

  @override
  String get dashHeroNext => 'Lo que sigue';

  @override
  String get dashHeroNoNext => 'Todo libre';

  @override
  String get dashHeroToCloseOut => 'Por cerrar';

  @override
  String dashHeroToCloseOutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trabajos con la fecha pasada',
      one: '1 trabajo con la fecha pasada',
    );
    return '$_temp0';
  }

  @override
  String get dashHeroNoNextHint => 'Aún no hay trabajos agendados';

  @override
  String get dashHeroNow => 'Ahora mismo';

  @override
  String get dashHeroNowHint => 'Trabajo en curso';

  @override
  String get dashHeroLater => 'Más tarde hoy';

  @override
  String get dashHeroDoneToday => 'Completado hoy';

  @override
  String dashHeroDoneTodayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trabajos terminados hoy',
      one: '1 trabajo terminado hoy',
    );
    return '$_temp0';
  }

  @override
  String get dashHeroAllDone => 'Día terminado';

  @override
  String get dashHeroAllDoneHint => 'Todo el trabajo de hoy está listo';

  @override
  String get dashHeroOverdue => 'Pasó la hora';

  @override
  String dashFocusJobsToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trabajos hoy',
      one: '1 trabajo hoy',
      zero: 'Nada agendado hoy',
    );
    return '$_temp0';
  }

  @override
  String dashFocusEstimated(String amount) {
    return '$amount estimado en trabajos próximos';
  }

  @override
  String get dashOpenJobs => 'Trabajos abiertos';

  @override
  String get dashAllJobs => 'Todos los trabajos';

  @override
  String get dashCompleteProfileTitle => 'Completa tu perfil';

  @override
  String get completenessWhyFirstName =>
      'Los clientes ven tu nombre en cotizaciones, facturas y mensajes.';

  @override
  String get completenessWhyLastName =>
      'Los clientes ven tu nombre completo en cotizaciones, facturas y mensajes.';

  @override
  String get completenessWhyPhone =>
      'Para que los clientes te contacten y se pueda configurar tu línea de negocio.';

  @override
  String get completenessWhyServiceAddress =>
      'Nos ayuda a mostrarte en trabajos cerca de tu zona.';

  @override
  String get completenessWhyZipcode =>
      'Define tu número local y te muestra a clientes cercanos. Sin esto recibes un número no local y no apareces en las búsquedas.';

  @override
  String get completenessWhyBusinessName =>
      'Los clientes no pueden encontrarte ni contratarte hasta que tu negocio tenga nombre.';

  @override
  String get completenessWhyServiceArea =>
      'Define tu número local y te muestra a clientes cercanos. Sin esto recibes un número no local y no apareces en las búsquedas.';

  @override
  String get completenessWhyPrimarySpecialty =>
      'Los clientes buscan por oficio. Elige el tuyo o no te verán para esos trabajos.';

  @override
  String get completenessWhyVerification =>
      'Verifícate para que los clientes puedan contratarte. Sube una identificación para desbloquear trabajos públicos.';

  @override
  String get qaSnap => 'Foto';

  @override
  String get qaNewJob => 'Trabajo';

  @override
  String get qaTextToJob => 'Texto → Trabajo';

  @override
  String get qaSchedule => 'Agenda';

  @override
  String get qaQuote => 'Cotizar';

  @override
  String get qaMarkDone => 'Completar';

  @override
  String get qaTrack => 'Rastrear';

  @override
  String get qaReceipt => 'Recibo';

  @override
  String get qaTimer => 'Tiempo';

  @override
  String get qaMileage => 'Kilometraje';

  @override
  String get customersTitle => 'Clientes';

  @override
  String get customerDelete => 'Eliminar cliente';

  @override
  String get customerDeleteConfirmTitle => '¿Eliminar este cliente?';

  @override
  String get customerDeleteConfirmBody =>
      'Esto elimina el cliente y su registro local. No se puede deshacer.';

  @override
  String get customerDeleted => 'Cliente eliminado';

  @override
  String get customersEmpty =>
      'Aún no hay clientes. Agrega el primero para empezar a registrar trabajos.';

  @override
  String get customersAdd => 'Agregar cliente';

  @override
  String get customerNew => 'Nuevo cliente';

  @override
  String get customerFirstName => 'Nombre';

  @override
  String get customerLastName => 'Apellido';

  @override
  String get customerName => 'Nombre';

  @override
  String get customerPhone => 'Teléfono';

  @override
  String get customerEmail => 'Correo';

  @override
  String get customerAddress => 'Dirección';

  @override
  String get customerNotes => 'Notas';

  @override
  String get customerSaved => 'Cliente guardado';

  @override
  String customerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clientes',
      one: '1 cliente',
      zero: 'Sin clientes',
    );
    return '$_temp0';
  }

  @override
  String get jobsTitle => 'Trabajos';

  @override
  String get jobsEmpty => 'Aún no hay trabajos. Crea uno para empezar.';

  @override
  String get jobStatActive => 'En progreso';

  @override
  String get jobStatScheduled => 'Agendados';

  @override
  String get jobStatPipeline => 'En curso';

  @override
  String get jobStatCompleted => 'Completados';

  @override
  String get jobStep1 =>
      'Agrega un trabajo desde un prospecto, una estimación o a mano.';

  @override
  String get jobStep2 => 'Agéndalo y lo ponemos en tu calendario.';

  @override
  String get jobStep3 => 'Desliza para marcarlo hecho y factura con un toque.';

  @override
  String get sortScheduledSoon => 'Agendado: más próximo';

  @override
  String get jobNew => 'Nuevo trabajo';

  @override
  String get jobService => 'Servicio';

  @override
  String get jobServiceHint =>
      '¿Cuál es el trabajo? ej. Limpieza profunda de alberca';

  @override
  String get jobPhotos => 'Fotos';

  @override
  String get showcaseTitle => 'Muestra este trabajo';

  @override
  String get showcaseBody =>
      'Ponlo en nuestra página pública con el antes y después, lo que cobraste y el estado. Sin dirección ni nombre del cliente.';

  @override
  String get showcasePublish => 'Mostrarlo';

  @override
  String get showcaseLive => 'En la página pública';

  @override
  String get showcaseLiveBody =>
      'Cualquiera ve las fotos, el precio y el estado. Nada más.';

  @override
  String get showcaseWithdraw => 'Quitarlo';

  @override
  String get showcaseWithdrawn => 'Quitado.';

  @override
  String get showcasePublished => 'Ya está en la página pública.';

  @override
  String get showcaseView => 'Ver';

  @override
  String get showcaseNeeds => 'Para mostrar este trabajo';

  @override
  String get jobAddPhotos => 'Agregar';

  @override
  String get jobScheduledFor => 'Agendado para';

  @override
  String get driveNavigate => 'Navegar';

  @override
  String get driveShowTime => 'Ver tiempo de viaje';

  @override
  String get jobTasks => 'Lista de tareas';

  @override
  String get jobTasksEmpty => 'Aún no hay tareas';

  @override
  String get taskAdd => 'Agregar tarea';

  @override
  String get taskTitleHint => '¿Qué hay que hacer?';

  @override
  String get taskRoomHint => 'Habitación';

  @override
  String get taskAddPhoto => 'Agregar foto';

  @override
  String get taskAiFromText => 'Pegar una lista';

  @override
  String get taskAiFromPhoto => 'Escanear una foto';

  @override
  String get punchListParsing => 'Leyendo tu lista…';

  @override
  String get punchListFailed =>
      'No se pudo leer esa lista. Inténtalo de nuevo o agrega tareas a mano.';

  @override
  String get jobStatus => 'Estado';

  @override
  String get jobNotes => 'Notas';

  @override
  String get jobNotesEmpty => 'Añade notas sobre este trabajo';

  @override
  String get jobPriceLow => 'Precio mínimo';

  @override
  String get jobPriceHigh => 'Precio máximo';

  @override
  String get jobSaved => 'Trabajo guardado';

  @override
  String get jobContactName => 'Contacto';

  @override
  String get jobContactPhone => 'Teléfono';

  @override
  String get jobPasteMessage => 'Pega el mensaje del cliente';

  @override
  String get jobPasteHint =>
      'ej. \"El viernes a las 12pm, reparar una gotera en 1295 Warwick, llamar a John 555-1234\"';

  @override
  String get jobAutofill => 'Rellenar desde el mensaje';

  @override
  String get jobConvertFromMessage => 'Convertir en trabajo';

  @override
  String get msgCopy => 'Copiar';

  @override
  String get msgCopied => 'Copiado';

  @override
  String get msgReply => 'Responder';

  @override
  String get msgForward => 'Reenviar';

  @override
  String get msgDelete => 'Eliminar';

  @override
  String get msgDeleted => 'Mensaje eliminado';

  @override
  String get msgDeleteConfirm => '¿Eliminar este mensaje?';

  @override
  String get msgForwardPick => 'Reenviar a…';

  @override
  String get msgForwarded => 'Reenviado';

  @override
  String get msgSelectMode => 'Seleccionar mensajes';

  @override
  String msgSelectedCount(int count) {
    return '$count seleccionados';
  }

  @override
  String msgNewBelow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensajes nuevos',
      one: '1 mensaje nuevo',
    );
    return '$_temp0';
  }

  @override
  String get msgReplyingTo => 'Respondiendo a';

  @override
  String get chatDelete => 'Eliminar chat';

  @override
  String get chatDeleteConfirm =>
      '¿Eliminar toda esta conversación? No se puede deshacer.';

  @override
  String get chatDeleted => 'Conversación eliminada';

  @override
  String get chatPin => 'Fijar';

  @override
  String get chatUnpin => 'Quitar fijado';

  @override
  String get chatMute => 'Silenciar';

  @override
  String get chatUnmute => 'Activar sonido';

  @override
  String get chatMarkRead => 'Marcar como leído';

  @override
  String get chatMarkUnread => 'Marcar como no leído';

  @override
  String get chatMore => 'Más';

  @override
  String get chatPhotos => 'Fotos';

  @override
  String get chatNoPhotos => 'Aún no hay fotos en esta conversación';

  @override
  String get actionShare => 'Compartir';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get jobParsing => 'Leyendo el mensaje…';

  @override
  String get jobParseFilled => 'Rellenado desde el mensaje. Revisa y guarda';

  @override
  String get jobParseNothing => 'No encontré un trabajo en ese mensaje';

  @override
  String get jobSuggestPrice => 'Sugerir precio';

  @override
  String get jobGenerateQuote => 'Cotización + materiales';

  @override
  String get jobPriceSuggested => 'Precio sugerido. Ajústalo si hace falta';

  @override
  String get jobPricingThinking => 'Calculando…';

  @override
  String get jobMarkedDone => 'Marcado como hecho';

  @override
  String get swipeDone => 'Completar';

  @override
  String get swipeReschedule => 'Reagendar';

  @override
  String get swipeArchive => 'Archivar';

  @override
  String get jobRescheduled => 'Reagendado';

  @override
  String get jobNoSchedule => 'Sin fecha';

  @override
  String jobUpcomingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trabajos próximos',
      one: '1 trabajo próximo',
      zero: 'Sin trabajos próximos',
    );
    return '$_temp0';
  }

  @override
  String get jobPickCustomer => 'Cliente (opcional)';

  @override
  String get jobNoCustomer => 'Sin cliente';

  @override
  String get jobEdit => 'Editar trabajo';

  @override
  String get jobDelete => 'Eliminar trabajo';

  @override
  String get jobDeleteConfirm =>
      '¿Eliminar este trabajo? No se puede deshacer.';

  @override
  String get jobLinkedCustomer => 'Cliente';

  @override
  String get jobLinkedEstimates => 'Estimaciones';

  @override
  String get jobNoLinkedCustomer => 'Sin cliente vinculado';

  @override
  String get customerEdit => 'Editar cliente';

  @override
  String get customerMessage => 'Mensaje';

  @override
  String get customerLinkedJobs => 'Trabajos';

  @override
  String get customerCall => 'Llamar';

  @override
  String get customerNotFound => 'Cliente no encontrado';

  @override
  String get jobNotFound => 'Trabajo no encontrado';

  @override
  String get magicLinkTitle => 'Envía al cliente un link para subir fotos';

  @override
  String get magicLinkGenerate => 'Generar link';

  @override
  String get magicLinkGenerating => 'Generando...';

  @override
  String get magicLinkCopy => 'Copiar';

  @override
  String get magicLinkCopied => 'Link copiado';

  @override
  String get magicLinkShare => 'Compartir';

  @override
  String get magicLinkNoteHint => '¿Qué deben enviar? ej. fotos del deck';

  @override
  String get magicLinkFailed => 'No se pudo crear el link. Intenta de nuevo.';

  @override
  String get estimatorTitle => 'Nueva estimación';

  @override
  String get estimatorTabPhoto => 'Foto';

  @override
  String get estimatorTabText => 'Describir';

  @override
  String get estimatorTabLink => 'Magic link';

  @override
  String get estimatorAddPhotos => 'Agregar fotos';

  @override
  String get estimatorNoteHint => 'Agrega una nota (opcional)';

  @override
  String get estimatorDescribeHint =>
      'Describe el trabajo, ej. pintar una recámara de 12x14';

  @override
  String get estimatorAnalyze => 'Obtener estimación';

  @override
  String get estimatorAnalyzing => 'Analizando...';

  @override
  String get estimatorConfidenceMedium => 'Estimación inteligente';

  @override
  String get estimatorConfidenceLow => 'Estimación aproximada. Revísala bien';

  @override
  String get estimatorClarifyTitle => 'Unas preguntas rápidas';

  @override
  String get estimatorSaveDraft => 'Guardar borrador';

  @override
  String get estimatorOfflineSaved =>
      'Guardado. Procesaremos la estimación cuando vuelvas a tener conexión.';

  @override
  String get estimatorNoPhotos => 'Agrega al menos una foto primero.';

  @override
  String get estimatesTitle => 'Estimaciones';

  @override
  String get estimatesEmpty =>
      'Aún no hay estimaciones. Toma una foto para crear tu primera cotización.';

  @override
  String get estimateStatPipeline => 'En curso';

  @override
  String get estimateStatWon => 'Ganadas';

  @override
  String get estimateStatWinRate => 'Tasa de éxito';

  @override
  String get estimateStatCount => 'Estimaciones';

  @override
  String get estimateStep1 =>
      'Toma una foto y recibe el alcance y un rango de precio.';

  @override
  String get estimateStep2 => 'Ajústala y envíala al cliente.';

  @override
  String get estimateStep3 =>
      'Convierte una estimación aceptada en trabajo con un toque.';

  @override
  String get estimateStatusDraft => 'Borrador';

  @override
  String get estimateStatusSent => 'Enviada';

  @override
  String get estimateStatusAccepted => 'Aceptada';

  @override
  String get estimateStatusExpired => 'Expirada';

  @override
  String get estimateLabor => 'Mano de obra';

  @override
  String get estimateMaterials => 'Materiales';

  @override
  String get estimateMarkup => 'Margen';

  @override
  String get estimateRange => 'Estimación';

  @override
  String get estimateSend => 'Enviar al cliente';

  @override
  String get estimateConvert => 'Convertir en trabajo';

  @override
  String get estimateDelete => 'Eliminar estimación';

  @override
  String get estimateSent => 'Estimación enviada';

  @override
  String get estimateSharePdf => 'Compartir PDF';

  @override
  String get estimatePrint => 'Imprimir';

  @override
  String get estimateConverted => 'Convertida en trabajo';

  @override
  String get estimateNotFound => 'Estimación no encontrada';

  @override
  String get invoicesTitle => 'Facturas';

  @override
  String get invoicesEmpty =>
      'Aún no hay facturas. Crea una desde un trabajo completado.';

  @override
  String get invoiceNew => 'Nueva factura';

  @override
  String get invoiceTotal => 'Total';

  @override
  String get invoiceStatusDraft => 'Borrador';

  @override
  String get invoiceStatusSent => 'Enviada';

  @override
  String get invoiceStatusPaid => 'Pagada';

  @override
  String get invoiceStatusOverdue => 'Vencida';

  @override
  String get invoiceSend => 'Enviar al cliente';

  @override
  String get invoiceViewPdf => 'Ver PDF';

  @override
  String get invoiceMarkPaid => 'Marcar pagada';

  @override
  String get invoiceSent => 'Factura enviada';

  @override
  String get invoicePaid => 'Marcada como pagada';

  @override
  String get invoiceAmount => 'Monto';

  @override
  String get invoiceNotFound => 'Factura no encontrada';

  @override
  String get receiptsTitle => 'Recibos';

  @override
  String get receiptsEmpty =>
      'Aún no hay recibos. Escanea uno para registrar tus gastos.';

  @override
  String get receiptStatMonth => 'Este mes';

  @override
  String get receiptStatYear => 'Este año';

  @override
  String get receiptStatCount => 'Recibos';

  @override
  String get receiptStatTopVendor => 'Proveedor top';

  @override
  String get receiptStep1 =>
      'Escanea un recibo y leemos el proveedor y el total por ti.';

  @override
  String get receiptStep2 => 'Asígnalo a un trabajo y una categoría.';

  @override
  String get receiptStep3 => 'Exporta un CSV limpio en temporada de impuestos.';

  @override
  String get receiptDetailTitle => 'Recibo';

  @override
  String get receiptEdit => 'Editar recibo';

  @override
  String get receiptEditTotal => 'Total';

  @override
  String get receiptEditNotes => 'Notas';

  @override
  String get receiptSaved => 'Recibo actualizado';

  @override
  String get receiptCategory => 'Categoría';

  @override
  String get receiptItems => 'Artículos';

  @override
  String get receiptDeleteConfirmTitle => '¿Eliminar este recibo?';

  @override
  String get receiptDeleteConfirmBody =>
      'Esto quita el recibo y su foto de tus registros.';

  @override
  String get receiptDeleted => 'Recibo eliminado';

  @override
  String get receiptViewPhoto => 'Ver foto';

  @override
  String get receiptFromGallery => 'Galería';

  @override
  String get receiptReadingAi => 'Leyendo el recibo…';

  @override
  String get expenseMaterials => 'Materiales';

  @override
  String get expenseTools => 'Herramientas';

  @override
  String get expenseFuel => 'Combustible';

  @override
  String get expenseEquipmentRental => 'Renta de equipo';

  @override
  String get expenseSubcontractor => 'Subcontratista';

  @override
  String get expensePermits => 'Permisos y tarifas';

  @override
  String get expenseOffice => 'Oficina';

  @override
  String get expenseMeals => 'Comidas';

  @override
  String get expenseOther => 'Otro';

  @override
  String get receiptCapture => 'Escanear recibo';

  @override
  String get receiptVendor => 'Proveedor';

  @override
  String get receiptTotal => 'Total';

  @override
  String get receiptScanning => 'Leyendo el recibo...';

  @override
  String get receiptScanFailed => 'No se pudo leer. Ingresa los datos a mano.';

  @override
  String get receiptSave => 'Guardar recibo';

  @override
  String get receiptDelete => 'Eliminar recibo';

  @override
  String get receiptDate => 'Fecha';

  @override
  String get receiptNotFound => 'Recibo no encontrado';

  @override
  String get mileageTitle => 'Kilometraje';

  @override
  String get mileageEmpty => 'Aún no hay viajes registrados.';

  @override
  String get mileageStatDeduction => 'Deducción (año)';

  @override
  String get mileageStatYearMiles => 'Millas este año';

  @override
  String get mileageStatTrips => 'Viajes';

  @override
  String get mileageStatAvg => 'Viaje prom.';

  @override
  String get mileageStep1 =>
      'Registra un viaje o inícialo para rastrearlo en vivo.';

  @override
  String get mileageStep2 =>
      'Agrega el propósito para tenerlo listo para impuestos.';

  @override
  String get mileageStep3 => 'Sumamos tus millas deducibles automáticamente.';

  @override
  String get mileageDeductionLabel => 'Deducción';

  @override
  String get mileageDuration => 'Duración';

  @override
  String get mileagePurpose => 'Propósito';

  @override
  String get mileagePurposeHint =>
      'ej. Ir al sitio de trabajo, compra de material';

  @override
  String get mileageDate => 'Fecha';

  @override
  String get mileageDetailTitle => 'Viaje';

  @override
  String get mileageRouteLabel => 'Ruta';

  @override
  String get mileageDeleteConfirmTitle => '¿Eliminar este viaje?';

  @override
  String get mileageDeleteConfirmBody =>
      'Esto quita el viaje y su deducción de tu registro.';

  @override
  String get mileageDeleted => 'Viaje eliminado';

  @override
  String get mileageStart => 'Iniciar viaje';

  @override
  String get mileageEnd => 'Terminar viaje';

  @override
  String get mileageMiles => 'Millas';

  @override
  String get mileageNew => 'Registrar viaje';

  @override
  String get mileageTripOpen => 'Viaje en curso';

  @override
  String get mileageNotes => 'Notas';

  @override
  String get mileageSave => 'Guardar viaje';

  @override
  String get mileageStarted => 'Inició';

  @override
  String get mileageEnded => 'Terminó';

  @override
  String get messengerTitle => 'Mensajes';

  @override
  String get messengerNewSms => 'Mensaje nuevo';

  @override
  String get messengerCompose => 'Redactar';

  @override
  String get newSmsToLabel => 'Para';

  @override
  String get newSmsToHint => 'Nombre o número de teléfono';

  @override
  String get newSmsSearchCustomer => 'Buscar cliente';

  @override
  String get newSmsCustomerNoPhone =>
      'Este cliente aún no tiene número de teléfono. Agrégale uno primero.';

  @override
  String get newSmsMessageHint => 'Mensaje';

  @override
  String newSmsIntroWithBusiness(Object name, Object business) {
    return '$name de $business. Por favor responde con tu nombre, dirección del servicio, una breve descripción del trabajo y cualquier foto relacionada.';
  }

  @override
  String newSmsIntroName(Object name) {
    return 'Te escribe $name. Por favor responde con tu nombre, dirección del servicio, una breve descripción del trabajo y cualquier foto relacionada.';
  }

  @override
  String get newSmsIntroGeneric =>
      '¡Hola! Por favor responde con tu nombre, dirección del servicio, una breve descripción del trabajo y cualquier foto relacionada.';

  @override
  String get newSmsSend => 'Enviar mensaje';

  @override
  String get newSmsNoBusinessLine =>
      'Configura tu línea de negocio para poder textear a tus clientes.';

  @override
  String get threadsEmpty =>
      'Aún no hay conversaciones. Los mensajes nuevos de clientes aparecen aquí.';

  @override
  String get threadFilterAll => 'Todas';

  @override
  String get threadFilterUnread => 'Sin leer';

  @override
  String get threadFilterAi => 'Auto';

  @override
  String get threadAiActive => 'La IA responde';

  @override
  String get threadAiPaused => 'Manual';

  @override
  String get threadTakeOver => 'Tomar control';

  @override
  String get threadAiOn => 'Encender IA';

  @override
  String get threadAiOff => 'Apagar IA';

  @override
  String get threadAiPausedByReply =>
      'Respondiste tú, así que la IA se pausó en este chat. Toca \"Encender IA\" cuando quieras que vuelva a responder.';

  @override
  String get threadForceBook => 'Forzar reserva';

  @override
  String get threadForceBookTip => 'Arma el trabajo con esta conversación';

  @override
  String get threadForceBookReading => 'Leyendo la conversación...';

  @override
  String get threadForceBookNothing =>
      'Todavía no hay suficiente en esta conversación. Agrega el servicio, la dirección o una hora e intenta de nuevo.';

  @override
  String get threadForceBookTitle => 'Forzar reserva';

  @override
  String get threadLetAi => 'Dejar que responda solo';

  @override
  String get threadViewJob => 'Ver trabajo';

  @override
  String threadJobsCount(int current, int total) {
    return '$current de $total trabajos';
  }

  @override
  String get threadSwipeJobs => 'Desliza';

  @override
  String get threadJobDone => 'Hecho';

  @override
  String get threadProvider => 'Profesional';

  @override
  String get threadInputHint => 'Escribe un mensaje';

  @override
  String get threadAttachPhoto => 'Adjuntar una foto';

  @override
  String get threadAssist => 'Sugerir respuesta';

  @override
  String get threadAssistIntro =>
      '¡Gracias por escribir! Estos son mis próximos horarios disponibles:';

  @override
  String get threadAssistOutro => 'Dime cuál te funciona y te paso un precio.';

  @override
  String get threadAssistNoSlots =>
      '¡Gracias por escribir! Reviso mi agenda y enseguida te paso horarios y un precio.';

  @override
  String get threadAssistReady => 'Respuesta lista. Revísala y envíala';

  @override
  String threadWelcomeTitle(String name) {
    return 'Salúdalo a $name';
  }

  @override
  String get threadWelcomeBody =>
      'Este es el inicio de tu conversación. Mantenla amable y profesional.';

  @override
  String get threadGreetingHi => '¡Hola! 👋';

  @override
  String get threadGreetingAvailability =>
      '¡Hola! ¿Tienes disponibilidad esta semana?';

  @override
  String get threadGreetingQuote => '¡Hola! ¿Me podrías pasar una cotización?';

  @override
  String get threadEmpty => 'Inicia la conversación.';

  @override
  String get threadNotFound => 'Conversación no encontrada';

  @override
  String get threadAskAi => 'Preguntar a la IA';

  @override
  String get threadTextCustomer => 'Escribir al cliente';

  @override
  String get threadPrivateBanner => 'Solo tú. El cliente no verá esto.';

  @override
  String get threadPrivateHint => 'Dile al asistente qué hacer…';

  @override
  String get threadPrivateBadge => 'Solo tú';

  @override
  String referralInboxTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pros te pasaron trabajos',
      one: 'Un pro te pasó un trabajo',
    );
    return '$_temp0';
  }

  @override
  String get referralAccept => 'Tomarlo';

  @override
  String get referralDecline => 'Paso';

  @override
  String get referralAccepted => 'Es tuyo. El trabajo pasó a tu calendario.';

  @override
  String get referralDeclined =>
      'Lo dejaste pasar. Pueden ofrecérselo a alguien más.';

  @override
  String get feedTitle => 'Trabajo real';

  @override
  String get feedEmptyTitle => 'Todavía no hay trabajos';

  @override
  String get feedEmptyBody =>
      'Aquí aparecen trabajos antes-y-después de pros de todo el país.';

  @override
  String get feedBookThis => 'Reservar esto';

  @override
  String get feedBookAgain => 'Reservar de nuevo';

  @override
  String get feedYourPost => 'Tu publicación';

  @override
  String get profileFollow => 'Seguir';

  @override
  String get profileFollowing => 'Siguiendo';

  @override
  String get profileConnect => 'Conectar';

  @override
  String get profileConnectPending => 'Solicitado';

  @override
  String get profileBlock => 'Bloquear';

  @override
  String get profileUnblock => 'Desbloquear';

  @override
  String get profileReport => 'Reportar';

  @override
  String get profileFollowersLabel => 'Seguidores';

  @override
  String get profileFollowingLabel => 'Siguiendo';

  @override
  String profileFollowersCount(int count) {
    return '$count seguidores';
  }

  @override
  String profileFollowingCount(int count) {
    return '$count siguiendo';
  }

  @override
  String get profileConnectSent => 'Solicitud de conexión enviada';

  @override
  String get profileBlocked => 'Usuario bloqueado';

  @override
  String get profileAvailableForCollab => 'Abierto a colaborar';

  @override
  String profileYearsExperience(int years) {
    return '$years años de experiencia';
  }

  @override
  String get connectionsTitle => 'Conexiones';

  @override
  String get connectionsTabAll => 'Conexiones';

  @override
  String get connectionsTabRequests => 'Solicitudes';

  @override
  String get connectionsAccept => 'Aceptar';

  @override
  String get connectionsDecline => 'Rechazar';

  @override
  String get connectionsEmpty => 'Aún no tienes conexiones';

  @override
  String get connectionsRequestsEmpty => 'Sin solicitudes pendientes';

  @override
  String get savedTitle => 'Guardados';

  @override
  String get savedEmpty => 'Las publicaciones que guardes aparecen aquí';

  @override
  String get feedSave => 'Guardar';

  @override
  String get postDelete => 'Eliminar publicación';

  @override
  String get postDeleteConfirmTitle => '¿Eliminar esta publicación?';

  @override
  String get postDeleteConfirmBody =>
      'Esto elimina tu publicación de forma permanente. No se puede deshacer.';

  @override
  String get postDeleted => 'Publicación eliminada';

  @override
  String get postNotPosted =>
      'Esta publicación no se subió; nadie más la ve todavía.';

  @override
  String get postNotPostedTile => 'No publicada';

  @override
  String get postPostingTile => 'Publicando…';

  @override
  String get postPosting =>
      'Todavía se está subiendo. Aparecerá aquí cuando termine.';

  @override
  String get postNotPublished =>
      'Esta publicación no se publicó: una de sus fotos no pasó la revisión, por ejemplo porque muestra el nombre, la dirección o el teléfono de un cliente. Bórrala y publica el trabajo de nuevo con otras fotos.';

  @override
  String get postNotPublishedTile => 'No publicada';

  @override
  String get feedSaved => 'Guardado';

  @override
  String get feedShowMore => 'ver más';

  @override
  String get feedShowLess => 'ver menos';

  @override
  String get feedVideoEncoding => 'Codificando…';

  @override
  String get feedVideoFailed => 'No se pudo procesar el video';

  @override
  String get feedCommentsTitle => 'Comentarios';

  @override
  String get feedAddCommentHint => 'Añade un comentario…';

  @override
  String get feedTabFollowing => 'Siguiendo';

  @override
  String get feedTabDiscover => 'Descubrir';

  @override
  String get feedTabTrending => 'Tendencia';

  @override
  String get blockedTitle => 'Usuarios bloqueados';

  @override
  String get blockedEmpty => 'No has bloqueado a nadie';

  @override
  String get feedLike => 'Me gusta';

  @override
  String get feedComment => 'Comentar';

  @override
  String get feedShare => 'Compartir';

  @override
  String get feedCostLabor => 'Mano de obra';

  @override
  String get feedCostMaterials => 'Materiales';

  @override
  String get feedCostTotal => 'Total';

  @override
  String get postNewTitle => 'Comparte un trabajo terminado';

  @override
  String get postPickJob => 'Elige un trabajo completado';

  @override
  String get postMediaSection => 'Fotos y video';

  @override
  String get postAddVideo => 'Agregar video (máx 1 min)';

  @override
  String get postVideoReady => 'Video listo';

  @override
  String get postVideoProcessing => 'Preparando video…';

  @override
  String get postVideoTooLarge =>
      'Ese video es muy grande incluso comprimido. Prueba uno más corto.';

  @override
  String postVideoTooLargeMb(int mb) {
    return 'Ese video es muy grande ($mb MB). El máximo es 200 MB, prueba uno más corto.';
  }

  @override
  String get postVideoCompressFailed =>
      'No se pudo procesar ese video. Prueba con otro.';

  @override
  String get postPickJobHint =>
      'Elige un trabajo terminado para mostrarlo, o agrega uno que hiciste antes.';

  @override
  String get postCreateJob => 'Agregar trabajo anterior';

  @override
  String get postCaption => 'Descripción';

  @override
  String get postCaptionHint => 'Cuenta un poco del trabajo';

  @override
  String get postPriceVisibility => 'Mostrar precio';

  @override
  String get postPublic => 'Mostrar total';

  @override
  String get postRanged => 'Mostrar un rango';

  @override
  String get postHidden => 'Ocultar precio';

  @override
  String get postAudience => 'Audiencia';

  @override
  String get postAudienceLocal => 'Feed local';

  @override
  String get postAudienceFollowers => 'Seguidores';

  @override
  String get postAudiencePrivate => 'Solo el cliente';

  @override
  String get postPublish => 'Publicar';

  @override
  String get postPublished => 'Publicado';

  @override
  String get postReviewRequestTitle => '¿Enviar solicitud de reseña?';

  @override
  String get postReviewRequestSend => 'Enviar solicitud';

  @override
  String get portfolioTitle => 'Portafolio';

  @override
  String get portfolioEmpty =>
      'Comparte tu primer trabajo terminado para iniciar tu portafolio.';

  @override
  String get contractorProfileVerified => 'Verificado';

  @override
  String get contractorProfileReviews => 'Reseñas';

  @override
  String get contractorProfilePortfolio => 'Trabajo reciente';

  @override
  String get contractorProfileMessage => 'Mensaje';

  @override
  String get contractorProfileBook => 'Reservar servicio';

  @override
  String get scheduleTitle => 'Agenda';

  @override
  String get scheduleToday => 'Hoy';

  @override
  String get scheduleUpcoming => 'Próximas';

  @override
  String get scheduleEmpty =>
      'Aún no hay citas. Encuentra un pro para reservar una.';

  @override
  String get scheduleOnTheWay => 'En camino';

  @override
  String get apptStatusScheduled => 'Agendada';

  @override
  String get apptStatusEnRoute => 'En camino';

  @override
  String get apptStatusInProgress => 'En proceso';

  @override
  String get apptStatusCompleted => 'Completada';

  @override
  String get apptStatusCancelled => 'Cancelada';

  @override
  String get apptMessage => 'Mensaje';

  @override
  String get apptReschedule => 'Reprogramar';

  @override
  String get apptCancel => 'Cancelar';

  @override
  String get apptCancelConfirmTitle => '¿Cancelar esta cita?';

  @override
  String get apptCancelConfirmBody =>
      'Se notificará a tu profesional que la cita fue cancelada.';

  @override
  String get apptCancelKeep => 'Conservar la cita';

  @override
  String get apptMessageNoThread =>
      'Aún no hay una conversación con este profesional.';

  @override
  String get apptNotFound => 'Cita no encontrada';

  @override
  String get searchPrompt => '¿Qué necesitas hacer?';

  @override
  String get searchHint => 'ej. limpiar mi deck, arreglar un lavabo';

  @override
  String get searchCategories => 'Buscar por categoría';

  @override
  String get searchNearbyPros => 'Pros cerca de ti';

  @override
  String get searchOffline =>
      'La búsqueda necesita conexión. Mientras, revisa tu trabajo guardado.';

  @override
  String get searchBooked => 'Reservado. Míralo en Agenda.';

  @override
  String get notifTitle => 'Notificaciones';

  @override
  String get notifEmpty => 'Estás al día.';

  @override
  String get notifMarkAllRead => 'Marcar todo leído';

  @override
  String get notifEnable => 'Activar notificaciones';

  @override
  String get notifActionReply => 'Responder';

  @override
  String get notifActionMarkRead => 'Marcar leído';

  @override
  String get notifReplyFailed => 'No se pudo enviar. Toca para abrir el chat.';

  @override
  String get alarmOnMyWay => 'Voy en camino';

  @override
  String get alarmSnooze => 'Posponer 10 min';

  @override
  String get alarmOpen => 'Abrir';

  @override
  String get dashEmptyTitle => 'Vamos a configurarte';

  @override
  String get dashEmptyBody =>
      'Agrega tu primer trabajo y cliente. Todo se guarda aquí en tu teléfono.';

  @override
  String get dashAddFirstJob => 'Agrega tu primer trabajo';

  @override
  String get statusPending => 'Pendiente';

  @override
  String get statusEstimated => 'Estimado';

  @override
  String get statusScheduled => 'Agendado';

  @override
  String get statusInProgress => 'En proceso';

  @override
  String get statusCompleted => 'Completado';

  @override
  String get statusCancelled => 'Cancelado';

  @override
  String get authSignIn => 'Iniciar sesión';

  @override
  String get authSignUp => 'Crear cuenta';

  @override
  String get authWelcomeBack => 'Bienvenido de nuevo.';

  @override
  String get authContinueGoogle => 'Continuar con Google';

  @override
  String get authContinueApple => 'Continuar con Apple';

  @override
  String get authEmail => 'Correo';

  @override
  String get authPassword => 'Contraseña';

  @override
  String get authPasswordHint => 'Crea una contraseña';

  @override
  String get authPasswordRule => 'Mínimo 8 caracteres.';

  @override
  String get authForgot => '¿Olvidaste tu contraseña?';

  @override
  String get authInvalidCredentials =>
      'El correo o la contraseña son incorrectos.';

  @override
  String get authNoAccount => '¿No tienes cuenta? Crear una';

  @override
  String get authHaveAccount => '¿Ya tienes cuenta? Inicia sesión';

  @override
  String get authName => 'Nombre';

  @override
  String get authFirstName => 'Nombre';

  @override
  String get authLastName => 'Apellido';

  @override
  String get authPhone => 'Teléfono';

  @override
  String get authBusinessName => 'Nombre del negocio';

  @override
  String get authProProfileTitle => 'Completa tu perfil pro';

  @override
  String get authProProfileBody =>
      'Esta cuenta aún no está configurada como contratista. Agrega el nombre de tu negocio para activar tus herramientas pro.';

  @override
  String get authProProfileConfirm => 'Activar perfil pro';

  @override
  String get authProProfileSkip => 'Continuar como cliente';

  @override
  String get authCreateAccount => 'Crear cuenta';

  @override
  String get authCreateAccountTitle => 'Crea tu cuenta';

  @override
  String get authCreateAccountSub =>
      'Sincroniza entre dispositivos y respalda todo lo que agregaste.';

  @override
  String get authOr => 'o';

  @override
  String get authWhyAccount =>
      'Puedes seguir usando la app sin una. La cuenta solo sincroniza tu trabajo a la nube.';

  @override
  String get authSignOut => 'Cerrar sesión';

  @override
  String get authSessionExpired => 'Tu sesión expiró. Vuelve a iniciar sesión.';

  @override
  String authSignedInAs(String name) {
    return 'Sesión de $name';
  }

  @override
  String get authSignInToSync => 'Inicia sesión para sincronizar';

  @override
  String get authAnonymous => 'Estás usando la app sin cuenta';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsAccount => 'Cuenta';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsDarkMode => 'Modo oscuro';

  @override
  String get settingsSync => 'Sincronización';

  @override
  String get settingsSyncNow => 'Sincronizar ahora';

  @override
  String settingsPendingChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios por sincronizar',
      one: '1 cambio por sincronizar',
      zero: 'Todo guardado',
    );
    return '$_temp0';
  }

  @override
  String get settingsSubscription => 'Suscripción';

  @override
  String get settingsManagePlan => 'Administrar plan';

  @override
  String get settingsFreePlan => 'Plan gratis';

  @override
  String get settingsTier1Plan => 'Plan Pro';

  @override
  String get settingsTier2Plan => 'Plan Workforce';

  @override
  String get settingsFullAccessPlan => 'Acceso completo';

  @override
  String settingsFreeUntil(String date) {
    return 'Gratis hasta el $date';
  }

  @override
  String get settingsUpgradeToPro => 'Mejorar a Pro';

  @override
  String get settingsUpgradeToWorkforce => 'Mejorar a Workforce';

  @override
  String get settingsManageSubscription => 'Administrar suscripción';

  @override
  String get paywallTitle => 'Haz que cada cotización sea la mejor.';

  @override
  String get paywallTrial => 'Prueba gratis de 7 días';

  @override
  String get paywallStartTrial => 'Empezar prueba gratis';

  @override
  String get paywallRestore => 'Restaurar';

  @override
  String get paywallTerms => 'Términos';

  @override
  String get paywallPrivacy => 'Privacidad';

  @override
  String get paywallComingSoon =>
      'Las compras dentro de la app llegan pronto. Mientras tanto, todo lo que agregaste sigue gratis.';

  @override
  String get paywallPlanProTitle => 'Pro';

  @override
  String get paywallPlanWorkforceTitle => 'Workforce';

  @override
  String get paywallPlanLengthMonthly =>
      'Suscripción mensual con renovación automática';

  @override
  String get lockedTitle => 'Función premium';

  @override
  String get lockedUnlock => 'Desbloquear';

  @override
  String get errorGeneric => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get errorOffline => 'Estás sin conexión. Conéctate para hacer esto.';

  @override
  String get errorOfflineEstimate =>
      'Los estimados necesitan conexión. Guardamos tu foto y la procesaremos cuando vuelvas a estar en línea.';

  @override
  String get profileTitle => 'Editar perfil';

  @override
  String get profileSave => 'Guardar cambios';

  @override
  String get profileChangePassword => 'Cambiar contraseña';

  @override
  String get profileSignOut => 'Cerrar sesión';

  @override
  String get profileDeleteAccount => 'Eliminar cuenta';

  @override
  String get profileDeleteConfirm =>
      'Esto elimina tu cuenta de forma permanente y no se puede deshacer. ¿Estás seguro?';

  @override
  String get profileHourlyRate => 'Tarifa por hora';

  @override
  String get profileBusinessName => 'Nombre del negocio';

  @override
  String get profileServiceZip => 'Código postal de tu zona';

  @override
  String get profileServiceZipHint => 'ej. 39631';

  @override
  String get profileServiceZipDesc =>
      'Dónde trabajas. Lo usamos para darte un número local y para mostrarte a clientes cercanos.';

  @override
  String get profileServiceRadius => 'Qué tan lejos viajas (millas)';

  @override
  String get profileServiceRadiusHint => 'ej. 25';

  @override
  String get profileSaved => 'Perfil actualizado';

  @override
  String get profileChangePhoto => 'Cambiar foto';

  @override
  String get profileFirstName => 'Nombre';

  @override
  String get profileLastName => 'Apellido';

  @override
  String get profileEmail => 'Correo';

  @override
  String get profileEmailLocked =>
      'Tu correo es tu acceso y no se puede cambiar aquí.';

  @override
  String get profilePublicSection => 'Perfil público';

  @override
  String get profileTrades => 'Oficios que trabajas';

  @override
  String get profileHeadline => 'Titular';

  @override
  String get profileHeadlineHint => 'ej. Pintor con licencia · 10 años';

  @override
  String get profileBio => 'Acerca de';

  @override
  String get profileBioHint =>
      'Cuéntales a los clientes sobre tu trabajo y en qué te especializas.';

  @override
  String get profileYearsExpLabel => 'Años de experiencia';

  @override
  String get profileCollabHint =>
      'Avísales a otros pros que estás abierto a colaborar.';

  @override
  String get profilePhone => 'Teléfono';

  @override
  String get profileDangerZone => 'Zona de riesgo';

  @override
  String get changePasswordTitle => 'Cambiar contraseña';

  @override
  String get changePasswordCurrent => 'Contraseña actual';

  @override
  String get changePasswordNew => 'Nueva contraseña';

  @override
  String get forgotTitle => 'Restablecer contraseña';

  @override
  String get forgotEmail => 'Correo';

  @override
  String get forgotSendCode => 'Enviar código';

  @override
  String get forgotCode => 'Código de verificación';

  @override
  String get forgotNewPassword => 'Nueva contraseña';

  @override
  String get forgotReset => 'Restablecer contraseña';

  @override
  String get forgotCodeSent => 'Enviamos un código a tu correo';

  @override
  String get forgotIntro =>
      'Ingresa tu correo y te enviaremos un código para restablecer tu contraseña.';

  @override
  String get forgotSuccess => 'Contraseña restablecida. Inicia sesión.';

  @override
  String get verifyTitle => 'Verifícate';

  @override
  String get verifyTier1Required =>
      'La verificación es una función Pro. Mejora tu plan para enviar tu negocio a revisión.';

  @override
  String get verifyUpgrade => 'Ver planes';

  @override
  String get verifyStep1Title => 'Datos del negocio';

  @override
  String get verifyBusinessName => 'Nombre del negocio';

  @override
  String get verifyEin => 'EIN (opcional)';

  @override
  String get verifyZip => 'Código postal del área de servicio';

  @override
  String get verifyRadius => 'Radio de servicio';

  @override
  String verifyRadiusMiles(int miles) {
    return '$miles mi';
  }

  @override
  String get verifyStep2Title => 'Identidad';

  @override
  String get verifyIdFront => 'Frente del documento';

  @override
  String get verifyIdBack => 'Reverso del documento';

  @override
  String get verifySelfie => 'Selfie';

  @override
  String get verifyStep3Title => 'Portafolio';

  @override
  String get verifyPortfolio =>
      'Agrega algunas fotos de tu mejor trabajo. Puedes omitir esto por ahora.';

  @override
  String get verifyStep4Title => 'Acuerdo';

  @override
  String get verifyAgreeTerms =>
      'Acepto los términos de servicio y la política de verificación.';

  @override
  String get verifyAgree10dlc =>
      'Al proporcionar mi número, acepto recibir notificaciones por SMS de cuenta, citas y mensajería con clientes de Hometown Workforce. La frecuencia de mensajes puede variar. Pueden aplicar tarifas estándar de mensajes y datos. Responde STOP para cancelar. Responde HELP para ayuda. No compartiremos tu información móvil con terceros con fines promocionales o de marketing.';

  @override
  String get smsOptInTitle => 'Notificaciones SMS';

  @override
  String get smsOptInIntro =>
      'Ingresa tu número de celular personal para recibir alertas SMS de cuenta, citas y mensajería con clientes de Hometown Workforce. Este es el número donde recibes alertas, no tu línea de negocio.';

  @override
  String get smsOptInPhoneLabel => 'Tu número de teléfono móvil';

  @override
  String get smsOptInPhoneHint => '(555) 123-4567';

  @override
  String get smsOptInConsent =>
      'Al proporcionar tu número de teléfono, aceptas recibir notificaciones por SMS de cuenta, citas y mensajería con clientes de Hometown Workforce. La frecuencia de mensajes puede variar. Pueden aplicar tarifas estándar de mensajes y datos. Responde STOP para cancelar. Responde HELP para ayuda. No compartiremos tu información móvil con terceros con fines promocionales o de marketing.';

  @override
  String get smsOptInTerms => 'Términos de servicio';

  @override
  String get smsOptInPrivacy => 'Política de privacidad';

  @override
  String smsOptInPolicyLine(Object privacy, Object terms) {
    return 'Consulta nuestros $terms y $privacy.';
  }

  @override
  String get smsOptInSubmit => 'Registrarme para SMS';

  @override
  String get smsOptInDone => 'Te registraste para recibir SMS.';

  @override
  String get smsOptInError =>
      'No pudimos guardar tu registro para SMS. Revisa tu conexión e intenta de nuevo.';

  @override
  String get verifySubmit => 'Enviar solicitud';

  @override
  String get verifySubmitFailed =>
      'No pudimos enviar tu solicitud. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get verifySubmittedTitle => 'Solicitud enviada';

  @override
  String get verifySubmittedBody =>
      'Gracias. Revisamos las solicitudes en 48 horas y te avisaremos cuando estés verificado.';

  @override
  String get verifyComingSoon =>
      'Revisaremos tu solicitud y te contactaremos por correo.';

  @override
  String get trustChipUnverifiedTitle => 'Apróbate para recibir clientes';

  @override
  String get trustChipUnverifiedBody =>
      'Usa todas tus herramientas desde ya. Para que los clientes te contraten y aceptar trabajos referidos, pide la aprobación de un administrador. Es gratis.';

  @override
  String get trustChipUnverifiedCta => 'Obtener aprobación';

  @override
  String get trustChipReviewTitle => 'Solicitud en revisión';

  @override
  String get trustChipReviewBody =>
      'Estamos revisando tus datos. Podrás recibir clientes en cuanto te aprueben; mientras, sigue usando tus herramientas.';

  @override
  String get trustChipRejectedTitle => 'La aprobación necesita atención';

  @override
  String get trustChipRejectedBody =>
      'Tu solicitud no fue aprobada. Revisa el motivo y vuelve a enviarla.';

  @override
  String get trustChipRejectedCta => 'Revisar y reenviar';

  @override
  String get trustChipApprovedTitle => 'Pro Aprobado';

  @override
  String get trustChipApprovedBody =>
      'Estás verificado. Los clientes pueden contratarte y otros pros pueden referirte trabajo.';

  @override
  String get trustGateTitle => 'Necesitas aprobación';

  @override
  String trustGateBody(Object action) {
    return 'Un administrador debe aprobarte antes de que puedas $action. Es gratis: solo agrega algunos datos para que los clientes confíen en ti.';
  }

  @override
  String get trustGateActionReceiveClients => 'ser contratado por clientes';

  @override
  String get trustGateActionReceiveReferrals => 'aceptar trabajos referidos';

  @override
  String get trustGateActionPublicProfile => 'publicar tu perfil público';

  @override
  String get trustGateCta => 'Obtener aprobación';

  @override
  String get approvedProBadge => 'Pro Aprobado';

  @override
  String get phoneTitle => 'Línea de negocio';

  @override
  String get phoneActivating => 'Activando tu línea de negocio...';

  @override
  String get phoneActivatingBody =>
      'Tu número se está aprovisionando. Vuelve en un momento.';

  @override
  String get phoneNeedsZipTitle => '¿Dónde trabajas?';

  @override
  String get phoneNeedsZipBody =>
      'Agrega el código postal de tu zona de servicio para darte un número local a tus clientes. La gente contesta mucho más a un número local.';

  @override
  String get phoneNeedsZipAction => 'Agregar tu zona de servicio';

  @override
  String get phoneNumber => 'Tu número de negocio';

  @override
  String get phoneCopy => 'Copiar';

  @override
  String get phoneCopied => 'Número copiado';

  @override
  String get phoneUsage => 'Uso este mes';

  @override
  String phoneCalls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count llamadas',
      one: '1 llamada',
    );
    return '$_temp0';
  }

  @override
  String phoneTexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensajes',
      one: '1 mensaje',
    );
    return '$_temp0';
  }

  @override
  String get phoneBehavior => 'Comportamiento de la línea';

  @override
  String get phoneGreeting => 'Saludo';

  @override
  String get phoneGreetingHint =>
      'Lo primero que dice el asistente a un cliente nuevo que escribe a este número.';

  @override
  String get phoneAutoReply => 'Respuesta automática con IA';

  @override
  String get phoneAutoReplyDesc =>
      'El asistente contesta los mensajes nuevos y da seguimiento hasta agendar el trabajo. Desactívala para responder cada mensaje tú mismo.';

  @override
  String get phoneBusinessHours => 'Solo en horario de negocio';

  @override
  String get phoneBusinessHoursDesc =>
      'Fuera de tu horario, el asistente le avisa al cliente que respondes el siguiente día hábil.';

  @override
  String get phoneVacation => 'Modo vacaciones';

  @override
  String get phoneVacationDesc =>
      'Pausa nuevas reservas. El asistente sigue respondiendo con amabilidad y guarda el contacto para después.';

  @override
  String get phoneForwarding => 'Desviar llamadas a mi teléfono';

  @override
  String get phoneForwardingDesc =>
      'Las llamadas a tu número de negocio suenan en tu teléfono personal.';

  @override
  String get phoneForwardNumber => 'Reenviar a este número';

  @override
  String get phoneForwardNumberHint => 'ej. (555) 123-4567';

  @override
  String get phoneSave => 'Guardar ajustes';

  @override
  String get phoneSaved => 'Ajustes guardados';

  @override
  String get phoneTier2Required =>
      'La línea de negocio es una función Workforce. Mejora tu plan para reclamar tu número.';

  @override
  String get phoneUpgrade => 'Ver planes';

  @override
  String get phoneActiveLabel => 'Activa';

  @override
  String get phoneHowTitle => 'Cómo funciona tu línea';

  @override
  String get phoneHowStep1 =>
      'Comparte este número con tus clientes, o ponlo en tu camioneta, tarjetas y anuncios.';

  @override
  String get phoneHowStep2 =>
      'Cuando te escriben, tu asistente responde al instante: contesta dudas, cotiza y agenda trabajos.';

  @override
  String get phoneHowStep3 =>
      'Cada conversación llega a tu bandeja. Entra cuando quieras y el asistente se hace a un lado.';

  @override
  String get phoneUsageCalls => 'Llamadas';

  @override
  String get phoneUsageTexts => 'Mensajes';

  @override
  String get settingsEditProfile => 'Editar perfil';

  @override
  String get settingsBusinessLine => 'Línea de negocio';

  @override
  String get menuViewAsConsumer => 'Ver como cliente';

  @override
  String get menuViewAsContractor => 'Volver a la vista de contratista';

  @override
  String get menuGetVerified => 'Verifícate';

  @override
  String get menuVerificationPending => 'Verificación pendiente';

  @override
  String get menuVerifiedBadge => 'Pro verificado';

  @override
  String get menuHelpSupport => 'Ayuda y soporte';

  @override
  String get menuPlanFree => 'Plan gratuito';

  @override
  String get menuPlanTier1 => 'Kit profesional';

  @override
  String get menuPlanTier2 => 'Workforce pro';

  @override
  String get menuGuestTitle => 'Invitado';

  @override
  String get menuGuestSubtitle =>
      'Inicia sesión para sincronizar entre dispositivos';

  @override
  String get menuOpenProfile => 'Menú de cuenta';

  @override
  String get authSignOutConfirmBody =>
      'Puedes volver a iniciar sesión cuando quieras. Tus datos quedan seguros en este dispositivo.';

  @override
  String get reportPostAction => 'Reportar publicación';

  @override
  String get reportPostTitle => '¿Por qué la reportas?';

  @override
  String get reportReasonSpam => 'Spam o engañosa';

  @override
  String get reportReasonInappropriate => 'Contenido inapropiado';

  @override
  String get reportReasonScam => 'Estafa o fraude';

  @override
  String get reportReasonOther => 'Otro motivo';

  @override
  String get reportSubmitted =>
      'Gracias. Nuestro equipo revisará esta publicación.';

  @override
  String get blockUserAction => 'Bloquear a este pro';

  @override
  String get blockUserConfirmTitle => '¿Bloquear a este pro?';

  @override
  String get blockUserConfirmBody =>
      'Ya no verás sus publicaciones en tu feed. Puedes desbloquearlo desde Ajustes.';

  @override
  String get blockUserDone => 'Pro bloqueado';

  @override
  String get blockedUsersTitle => 'Usuarios bloqueados';

  @override
  String get blockedUsersEmpty => 'No has bloqueado a nadie.';

  @override
  String get commonUnblock => 'Desbloquear';

  @override
  String get commonBlock => 'Bloquear';

  @override
  String get settingsPrivacySection => 'Privacidad y seguridad';

  @override
  String get settingsLegalSection => 'Legal';

  @override
  String get legalPrivacy => 'Política de privacidad';

  @override
  String get legalTerms => 'Términos del servicio';

  @override
  String get settingsAbout => 'Acerca de la app';

  @override
  String get aboutLicenses => 'Licencias de código abierto';

  @override
  String get authAgreeNotice => 'Al continuar aceptas nuestros';

  @override
  String get paywallPerkSnap => 'Cotiza desde una foto en segundos';

  @override
  String get paywallPerkMagicLink =>
      'Envía un enlace mágico para recibir fotos';

  @override
  String get paywallPerkUnlimited => 'Trabajos, fotos y recibos ilimitados';

  @override
  String get paywallPerkSync => 'Sincroniza en todos tus dispositivos';

  @override
  String get paywallHeadline => 'Elige el plan que hace crecer tu negocio';

  @override
  String get paywallSubhead =>
      'Empieza con 7 días de prueba gratis. Cancela cuando quieras.';

  @override
  String get paywallPerMonth => '/mes';

  @override
  String get paywallAutoRenew =>
      'Suscripción mensual con renovación automática';

  @override
  String get paywallPerYear => '/año';

  @override
  String paywallYearlyPerMonth(String price) {
    return 'Unos $price/mes';
  }

  @override
  String paywallYearlySave(int percent) {
    return 'Ahorra $percent%';
  }

  @override
  String get paywallAutoRenewYearly =>
      'Suscripción anual con renovación automática';

  @override
  String get paywallPlanLengthYearly =>
      'Suscripción anual con renovación automática';

  @override
  String get paywallProTagline => 'Lleva tus trabajos como un profesional';

  @override
  String get paywallWorkforceTagline => 'Deja que la IA atienda tu teléfono';

  @override
  String get paywallEverythingInPro => 'Todo lo de Pro, y además:';

  @override
  String get paywallMostPopular => 'Más popular';

  @override
  String get paywallContinue => 'Empezar prueba gratis';

  @override
  String get paywallSelectPlan => 'Seleccionar';

  @override
  String get paywallSelected => 'Seleccionado';

  @override
  String get paywallRestored => 'Compras restauradas';

  @override
  String get paywallNothingToRestore => 'No se encontraron compras anteriores';

  @override
  String get postGuidelinesNotice =>
      'Al publicar aceptas nuestras Normas de la comunidad';

  @override
  String get profileDeleteLocalDone =>
      'Tu cuenta y tus datos locales fueron eliminados.';

  @override
  String get paywallChoosePlan => 'Elige tu plan';

  @override
  String get paywallMonthly => 'Mensual';

  @override
  String get paywallYearly => 'Anual';

  @override
  String get paywallTierPro => 'Pro';

  @override
  String get paywallTierWorkforce => 'Workforce';

  @override
  String get paywallBestValue => 'Mejor precio';

  @override
  String get paywallPurchaseFailed =>
      'La compra no se completó. No se te cobró nada.';

  @override
  String get paywallLegalDisclosure =>
      'Las suscripciones se renuevan automáticamente por el mismo precio y período a menos que las canceles al menos 24 horas antes de que termine el período actual. El pago se carga a tu cuenta de la tienda al confirmar, y la renovación se cobra dentro de las 24 horas previas al fin del período. Administra o cancela cuando quieras en los ajustes de tu cuenta.';

  @override
  String get paywallHaveCode => '¿Tienes un código?';

  @override
  String get settingsRestorePurchases => 'Restaurar compras';

  @override
  String get jobAddress => 'Dirección';

  @override
  String get jobMarkDone => 'Marcar terminado';

  @override
  String get jobCreateInvoice => 'Crear factura';

  @override
  String get jobViewInvoice => 'Ver factura';

  @override
  String get jobViewEstimate => 'Ver cotización';

  @override
  String get jobDraftInvoiceTitle =>
      'Este trabajo ya tiene una factura en borrador';

  @override
  String jobDraftInvoiceBody(String amount) {
    return '$amount, sin enviar. Ábrela para terminarla, o crea otra si es un cobro aparte.';
  }

  @override
  String get jobDraftInvoiceOpen => 'Abrir el borrador';

  @override
  String get jobDraftInvoiceNew => 'Crear otra factura';

  @override
  String jobInvoiceRow(String number) {
    return 'Factura $number';
  }

  @override
  String get customerText => 'Mensaje SMS';

  @override
  String get estimateDeleteConfirm =>
      '¿Eliminar esta cotización? No se puede deshacer.';

  @override
  String get estimateViewJob => 'Ver trabajo vinculado';

  @override
  String get estimateSaved => 'Cotización guardada';

  @override
  String get commonShare => 'Compartir';

  @override
  String get invoiceSaved => 'Factura guardada';

  @override
  String get invoiceCreatedOn => 'Creada';

  @override
  String get invoiceSentOn => 'Enviada';

  @override
  String get invoicePaidOn => 'Pagada';

  @override
  String get commonExportCsv => 'Exportar CSV';

  @override
  String get commonTotal => 'Total';

  @override
  String get commonSearchHint => 'Buscar';

  @override
  String get apptRescheduled => 'Cita reprogramada';

  @override
  String get threadFallbackName => 'Cliente';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Oscuro';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get errorNetwork => 'Problema de conexión. Inténtalo de nuevo.';

  @override
  String get errorTooManyRequests =>
      'Demasiados intentos. Espera un momento e inténtalo de nuevo.';

  @override
  String get errorServer => 'Algo falló de nuestro lado. Inténtalo de nuevo.';

  @override
  String get errorUnauthorized => 'Vuelve a iniciar sesión.';

  @override
  String get errorForbidden => 'No tienes acceso a eso.';

  @override
  String get errorConflict =>
      'Esto cambió en otro lugar. Desliza para actualizar.';

  @override
  String get errorSlotTaken => 'Esa hora ya está ocupada. Elige otra.';

  @override
  String get errorStorage =>
      'No se pudo guardar en este dispositivo. Inténtalo de nuevo.';

  @override
  String get feedBefore => 'Antes';

  @override
  String get feedAfter => 'Después';

  @override
  String get feedSending => 'Enviando';

  @override
  String get feedLocalPro => 'Pro local';

  @override
  String feedProNumber(String id) {
    return 'Pro #$id';
  }

  @override
  String get commentYou => 'Tú';

  @override
  String get commentDeleteTitle => '¿Eliminar comentario?';

  @override
  String get commentDeleteBody => 'Este comentario se eliminará para todos.';

  @override
  String get scheduleYourPro => 'Tu pro';

  @override
  String get jobCapReached =>
      'Llegaste al límite gratuito de 50 trabajos. Crea una cuenta para continuar.';

  @override
  String get feedShareFallback => 'Mira este trabajo local';

  @override
  String get categoryCleaning => 'Limpieza';

  @override
  String get categoryPlumbing => 'Plomería';

  @override
  String get categoryElectrical => 'Electricidad';

  @override
  String get categoryPainting => 'Pintura';

  @override
  String get categoryLandscaping => 'Jardinería';

  @override
  String get categoryHandyman => 'Mantenimiento';

  @override
  String get categoryMoving => 'Mudanzas';

  @override
  String get categoryHvac => 'Climatización';

  @override
  String get categoryRoofing => 'Techos';

  @override
  String get categoryFlooring => 'Pisos';

  @override
  String get categoryAppliances => 'Electrodomésticos';

  @override
  String get categoryPestControl => 'Control de plagas';

  @override
  String get calendarTitle => 'Agenda';

  @override
  String get calendarEmpty =>
      'Nada agendado todavía. Ponle fecha a un trabajo y aparecerá aquí.';

  @override
  String get calendarToday => 'Hoy';

  @override
  String get calendarThisWeek => 'Esta semana';

  @override
  String get calendarLater => 'Más adelante';

  @override
  String get calendarUnscheduled => 'Sin fecha';

  @override
  String get scheduleStatToday => 'Hoy';

  @override
  String get scheduleTimeBlocked => 'Horario bloqueado';

  @override
  String get scheduleTimeUnblocked => 'Horario liberado';

  @override
  String get scheduleSelectJobs => 'Seleccionar trabajos';

  @override
  String get scheduleMarkDone => 'Marcar hechos';

  @override
  String scheduleSelected(int count) {
    return '$count seleccionados';
  }

  @override
  String get scheduleStatWeek => 'Esta semana';

  @override
  String get scheduleStatUnscheduled => 'Sin agendar';

  @override
  String get scheduleStatNext => 'Siguiente';

  @override
  String get scheduleEmptyTitle => 'Este día está libre';

  @override
  String get scheduleEmptyMessage =>
      'No hay trabajos ni citas agendados. Agrega uno o configura tu disponibilidad para que los clientes puedan reservar.';

  @override
  String get scheduleAddJob => 'Nuevo trabajo';

  @override
  String get scheduleSetAvailability => 'Configurar disponibilidad';

  @override
  String get apptRate => 'Califica a tu pro';

  @override
  String get apptYourRating => 'Tu calificación';

  @override
  String get apptRateTitle => '¿Cómo te fue?';

  @override
  String get apptRateComment => 'Agrega un comentario (opcional)';

  @override
  String get apptRateSubmit => 'Enviar reseña';

  @override
  String get apptRated => '¡Gracias por tu reseña!';

  @override
  String get dashPaidWeek => 'Cobrado esta semana';

  @override
  String get dashOutstanding => 'Por cobrar';

  @override
  String get dashGetStarted => 'Primeros pasos';

  @override
  String get dashStepCustomer => 'Agrega tu primer cliente';

  @override
  String get dashStepJob => 'Crea tu primer trabajo';

  @override
  String get dashStepEstimate => 'Cotiza con una foto';

  @override
  String get commonUndo => 'Deshacer';

  @override
  String get lockTitle => 'Hometown Workforce está bloqueada';

  @override
  String get lockUnlock => 'Desbloquear';

  @override
  String get settingsAppLock => 'Desbloqueo biométrico';

  @override
  String get settingsAppLockFailed =>
      'No se pudo verificar. El bloqueo no cambió.';

  @override
  String get bookingConfirmedTitle => '¡Cita confirmada!';

  @override
  String get bookingConfirmedBody => 'Tu cita quedó confirmada.';

  @override
  String bookingConfirmedWith(String name) {
    return 'Tu cita con $name quedó confirmada.';
  }

  @override
  String get bookingViewAppointment => 'Ver cita';

  @override
  String get bookingKeepChatting => 'Seguir chateando';

  @override
  String get projectsTitle => 'Proyectos';

  @override
  String get projectsEmptyTitle => 'Aún no hay proyectos';

  @override
  String get projectsEmptyBody =>
      'Agrupa trabajos de varias visitas, como renovar el patio, en un plan que puedes agendar paso a paso.';

  @override
  String get projectsNew => 'Nuevo proyecto';

  @override
  String get projectsActive => 'Activos';

  @override
  String get projectsClosed => 'Cerrados';

  @override
  String projectsJobsProgress(int done, int total) {
    return '$done de $total trabajos';
  }

  @override
  String projectsNextVisit(String label) {
    return 'Próxima: $label';
  }

  @override
  String get projectStepBook => 'Agendar';

  @override
  String get projectStepMarkDone => 'Marcar como hecho';

  @override
  String get projectStepReopen => 'Volver a planeado';

  @override
  String get projectStepRemove => 'Quitar paso';

  @override
  String get projectAddStep => 'Agregar paso';

  @override
  String get projectStepHint => 'Título del paso';

  @override
  String get projectClose => 'Cerrar proyecto';

  @override
  String get projectReopen => 'Reabrir proyecto';

  @override
  String get projectDelete => 'Eliminar proyecto';

  @override
  String get projectDeleteConfirm =>
      '¿Eliminar este proyecto? Las citas agendadas se quedan en tu agenda.';

  @override
  String get projectStepLinked => 'Cita vinculada a tu proyecto.';

  @override
  String get projectDescribeLabel => '¿Qué quieres lograr?';

  @override
  String get projectDescribeHint => 'p. ej. renovar mi patio antes del verano';

  @override
  String get projectGeneratePlan => 'Generar plan';

  @override
  String get projectPlanSteps => 'Plan';

  @override
  String get projectTitleLabel => 'Nombre del proyecto';

  @override
  String get projectCreate => 'Crear proyecto';

  @override
  String get jobOnMyWay => 'Voy en camino';

  @override
  String jobOnMyWayMessage(String name) {
    return '¡Hola $name! Ya voy en camino a tu domicilio. Nos vemos pronto. (Enviado desde Hometown Workforce)';
  }

  @override
  String get messagesAnonTitle => 'Inicia sesión para mensajear';

  @override
  String get messagesAnonBody =>
      'Las conversaciones con clientes necesitan una cuenta para que las respuestas te lleguen donde sea.';

  @override
  String get socialAnonTitle => 'Inicia sesión para compartir tu trabajo';

  @override
  String get socialAnonBody =>
      'Crea una cuenta gratis para publicar trabajos terminados y construir tu reputación local.';

  @override
  String get authSignInCta => 'Inicia sesión o crea tu cuenta';

  @override
  String get feedEmptyCta => 'Buscar un pro';

  @override
  String get threadSearchHint => 'Buscar conversaciones';

  @override
  String get threadSortLabel => 'Ordenar';

  @override
  String get threadSortRecent => 'Actividad reciente';

  @override
  String get threadSortCreated => 'Más recientes';

  @override
  String get threadSortAppointment => 'Próxima cita';

  @override
  String get threadFilterAppointments => 'Trabajos activos';

  @override
  String get threadYouPrefix => 'Tú: ';

  @override
  String get threadNoMessages => 'Aún sin mensajes';

  @override
  String threadApptOn(String date) {
    return 'Cita $date';
  }

  @override
  String threadSearchEmpty(String query) {
    return 'Ninguna conversación coincide con “$query”';
  }

  @override
  String get estimatorTakePhoto => 'Tomar foto';

  @override
  String get estimatorFromGallery => 'Elegir de la galería';

  @override
  String get estimateLivePrices => 'Precios en vivo';

  @override
  String get estimateApproxPrice => 'Aprox.';

  @override
  String get calendarDayEmpty => 'Nada agendado para este día.';

  @override
  String get scheduleDayEmpty =>
      'Sin citas este día. Toca buscar para reservar un pro.';

  @override
  String get estimatorConvertToJob => 'Convertir en trabajo';

  @override
  String get estimatorUseInJob => 'Usar en este trabajo';

  @override
  String get estimatorConvertedToJob => 'Guardado como trabajo';

  @override
  String get estimatorMarkupHint => 'Cargo por recoger materiales';

  @override
  String get estimatorRefine => 'Afinar estimación';

  @override
  String get estimatorYourAnswer => 'Tu respuesta';

  @override
  String get commonAll => 'Todas';

  @override
  String get invoiceFilterOutstanding => 'Por cobrar';

  @override
  String get invoiceFilterPaid => 'Cobrado';

  @override
  String get invoiceFilterDraft => 'Borrador';

  @override
  String get invoiceSearchHint => 'Busca por cliente, trabajo o monto';

  @override
  String get invoiceStatOverdue => 'Vencidas';

  @override
  String get invoiceStatAvgDays => 'Días prom. de pago';

  @override
  String invoiceStatDays(int days) {
    return '${days}d';
  }

  @override
  String get invoiceActionResend => 'Reenviar al cliente';

  @override
  String get invoiceActionDuplicate => 'Duplicar';

  @override
  String get invoiceActionDelete => 'Eliminar factura';

  @override
  String get invoiceActionCopyNumber => 'Copiar # de factura';

  @override
  String get invoiceDeleted => 'Factura eliminada';

  @override
  String get invoiceDuplicated => 'Copia en borrador creada';

  @override
  String get invoiceNumberCopied => 'Número de factura copiado';

  @override
  String get invoiceDeleteConfirmTitle => '¿Eliminar esta factura?';

  @override
  String get invoiceDeleteConfirmBody =>
      'Esto elimina la factura permanentemente. No se puede deshacer.';

  @override
  String invoiceOverdueDays(int days) {
    return '${days}d vencida';
  }

  @override
  String get sortNewest => 'Más recientes';

  @override
  String get sortOldest => 'Más antiguas';

  @override
  String get sortAmountHigh => 'Monto: mayor a menor';

  @override
  String get sortAmountLow => 'Monto: menor a mayor';

  @override
  String get sortMilesHigh => 'Distancia: mayor a menor';

  @override
  String get sortMilesLow => 'Distancia: menor a mayor';

  @override
  String get sortBy => 'Ordenar por';

  @override
  String get commonDelete => 'Eliminar';

  @override
  String get invoiceStep1 => 'Elige un cliente y agrega conceptos';

  @override
  String get invoiceStep2 => 'Envía la factura con un toque';

  @override
  String get invoiceStep3 => 'Cobra y dale seguimiento aquí';

  @override
  String get invoiceEditTitle => 'Editar factura';

  @override
  String get invoiceBillTo => 'Facturar a';

  @override
  String get invoicePickCustomer => 'Elige un cliente';

  @override
  String get invoiceNoCustomer => 'Sin cliente vinculado';

  @override
  String invoiceAddCustomer(String name) {
    return 'Agregar \"$name\"';
  }

  @override
  String get invoiceAddCustomerNew => 'Agregar nuevo cliente';

  @override
  String get invoiceLineItems => 'Detalle';

  @override
  String get invoiceAddLine => 'Agregar concepto';

  @override
  String get invoiceAddService => 'Servicio';

  @override
  String get invoiceAddProduct => 'Producto';

  @override
  String get invoiceLineDesc => 'Descripción';

  @override
  String get invoiceLineQty => 'Cant.';

  @override
  String get invoiceLineUnitPrice => 'Precio unitario';

  @override
  String get invoiceImportEstimate => 'Importar de cotización';

  @override
  String get invoiceImportEstimateTitle => 'Elige una cotización';

  @override
  String get invoiceSubtotal => 'Subtotal';

  @override
  String get invoiceDiscount => 'Descuento';

  @override
  String get invoiceTax => 'Impuesto';

  @override
  String get invoiceTaxRate => 'Tasa de impuesto %';

  @override
  String get invoiceGrandTotal => 'Total';

  @override
  String get invoiceNotes => 'Notas';

  @override
  String get invoiceNotesHint => 'Términos de pago, agradecimiento, etc.';

  @override
  String get invoiceDueDate => 'Fecha de vencimiento';

  @override
  String get invoiceSetDueDate => 'Definir vencimiento';

  @override
  String get invoiceNoLines => 'Agrega al menos un concepto para facturar.';

  @override
  String get invoiceLineKindService => 'Servicio';

  @override
  String get invoiceLineKindProduct => 'Producto';

  @override
  String get invoiceNoEstimates => 'Aún no hay cotizaciones para importar.';

  @override
  String get jobsSearchHint => 'Buscar trabajos';

  @override
  String get jobFilterActive => 'En progreso';

  @override
  String get jobFilterScheduled => 'Agendados';

  @override
  String get jobFilterDone => 'Completados';

  @override
  String get listNoMatches => 'Sin coincidencias';

  @override
  String get feedNoCommentsYet => 'Sé el primero en comentar';

  @override
  String get contractorNoReviews => 'Aún no hay reseñas';

  @override
  String get projectLoadError =>
      'No se pudo cargar el proyecto. Desliza para reintentar.';

  @override
  String get estimatesSearchHint => 'Buscar estimaciones';

  @override
  String get projectsSearchHint => 'Buscar proyectos';

  @override
  String get receiptsSearchHint => 'Buscar recibos';

  @override
  String get mileageSearchHint => 'Buscar kilometraje';

  @override
  String get customersSearchHint => 'Buscar clientes';

  @override
  String get commonThisMonth => 'Este mes';

  @override
  String get commonAllTime => 'Todo';

  @override
  String get filterThisWeek => 'Esta semana';

  @override
  String get filterThisYear => 'Este año';

  @override
  String get estimatorLaborOnly =>
      'Solo mano de obra. Sin materiales detallados para este trabajo.';

  @override
  String get estimateApproxNote =>
      'Precios estimados. Confírmalos con tu proveedor.';

  @override
  String get commonSaving => 'Guardando…';

  @override
  String get commonEdit => 'Editar';

  @override
  String get estimateUnitPrice => 'Precio unitario';

  @override
  String get estimateQuantity => 'Cantidad';

  @override
  String get estimateEditMaterial => 'Editar material';

  @override
  String get customerLifetimeValue => 'Valor total';

  @override
  String get customerCompletedJobs => 'Completados';

  @override
  String get customerActiveJobs => 'Activos';

  @override
  String get customerMapAction => 'Mapa';

  @override
  String get feedAllCaughtUp => 'Estás al día';

  @override
  String get contractorStatRating => 'Calificación';

  @override
  String get contractorStatReviews => 'Reseñas';

  @override
  String get contractorStatProjects => 'Proyectos';

  @override
  String get estimateEach => 'c/u';

  @override
  String get estimateIncludeMaterials => 'Incluir materiales en la cotización';

  @override
  String get threadAssistant => 'Asistente';

  @override
  String get threadYou => 'Tú';

  @override
  String get threadCustomer => 'Cliente';

  @override
  String get dateToday => 'Hoy';

  @override
  String get dateYesterday => 'Ayer';

  @override
  String get dateTomorrow => 'Mañana';

  @override
  String get dateNextWeek => 'Próxima semana';

  @override
  String get datePick => 'Elegir fecha';

  @override
  String get jobCardEstimatedPrice => 'Precio estimado';

  @override
  String get jobCardTravelTime => 'Tiempo de viaje';

  @override
  String get jobCardLocationOff => 'Activar ubicación';

  @override
  String get jobCardStartTime => 'Inicio';

  @override
  String get jobCardLastMessage => 'Último mensaje';

  @override
  String jobCardJobsCount(int count) {
    return '$count trabajos';
  }

  @override
  String get threadAiAnswering => 'La IA responde por ti';

  @override
  String get invoiceNumber => 'Factura';

  @override
  String get invoiceFrom => 'De';

  @override
  String get invoiceServiceRendered => 'Servicio realizado';

  @override
  String get chatActionAppointmentConfirmed => 'Cita agendada';

  @override
  String get chatActionViewAppointment => 'Ver cita';

  @override
  String get chatActionProposedTime => 'Hora propuesta';

  @override
  String get chatActionAccept => 'Aceptar';

  @override
  String get chatActionPickAnother => 'Elegir otra';

  @override
  String get chatActionQuoteReady => 'Estimación lista';

  @override
  String get chatActionViewQuote => 'Revisar estimación';

  @override
  String get chatActionPhotoRequested => 'Se necesitan fotos';

  @override
  String get chatActionAddPhotos => 'Agregar fotos';

  @override
  String get chatActionPaymentReady => 'Pago listo';

  @override
  String get chatActionPayNow => 'Ver factura';

  @override
  String get chatActionDecisionNeeded => 'Necesita tu decisión';

  @override
  String get threadFilterArchived => 'Archivados';

  @override
  String get threadArchive => 'Archivar';

  @override
  String get threadUnarchive => 'Desarchivar';

  @override
  String get threadArchived => 'Conversación archivada';

  @override
  String get threadUnarchived => 'Conversación restaurada';

  @override
  String get gateSignInTitle => 'Inicia sesión para continuar';

  @override
  String get gateSignInBody =>
      'Crea una cuenta gratis para usar esta función y sincronizar entre dispositivos.';

  @override
  String get gateSignInCta => 'Iniciar sesión';

  @override
  String get gateTier1Title => 'Desbloquea con Pro';

  @override
  String get gateTier1Body =>
      'Función Pro. Obtén el estimador por foto, los magic links y más.';

  @override
  String get gateTier1Cta => 'Ver planes';

  @override
  String get gateTier2Title => 'Desbloquea con Workforce';

  @override
  String get gateTier2Body =>
      'Tu línea de negocio, respuestas automáticas y herramientas de ingresos vienen con Workforce (solo EE.UU.).';

  @override
  String get gateTier2Cta => 'Mejorar a Workforce';

  @override
  String get gateLockedBadge => 'Premium';

  @override
  String get viewingAsConsumer => 'Viendo como cliente';

  @override
  String get backToMyWork => 'Volver a mi trabajo';

  @override
  String get trackTitle => 'En camino';

  @override
  String get trackShareLocation => 'Compartir mi ubicación';

  @override
  String get trackStopSharing => 'Dejar de compartir';

  @override
  String get trackArrived => 'Llegué';

  @override
  String trackEtaMinutes(int min) {
    return 'a $min min';
  }

  @override
  String get trackArrivingNow => 'Llegando';

  @override
  String get trackProOnTheWay => 'Tu profesional va en camino';

  @override
  String get trackWaitingForPro =>
      'Esperando a que tu profesional comparta su ubicación…';

  @override
  String get trackNotSharingYet =>
      'Tu profesional aún no comparte su ubicación. Aparecerá aquí en cuanto lo haga.';

  @override
  String get trackGoBack => 'Volver';

  @override
  String get trackLocationDenied =>
      'Se necesita permiso de ubicación para compartir tu posición.';

  @override
  String get trackEnRouteCustomer => 'Tu profesional va hacia ti';

  @override
  String get trackNotificationTitle => 'Compartiendo tu ubicación en vivo';

  @override
  String get trackNotificationText =>
      'Tu cliente puede verte en camino. Toca Llegué o Detener para terminar.';

  @override
  String get trackNotificationChannel => 'Compartir viaje en vivo';

  @override
  String get trackProSharing => 'Compartiendo tu ubicación en vivo';

  @override
  String get trackProStartHint =>
      'Deja que tu cliente te vea llegar en tiempo real.';

  @override
  String get trackProSharingHint =>
      'Sigue compartiendo aunque bloquees el teléfono. Toca Llegué cuando llegues.';

  @override
  String get trackDestinationLabel => 'Vas hacia';

  @override
  String get trackStartRoute => 'Iniciar ruta';

  @override
  String get trackConnecting => 'Conectando…';

  @override
  String get trackConnectingLocation => 'Conectando con tu ubicación…';

  @override
  String trackInDistance(String distance) {
    return 'En $distance';
  }

  @override
  String get trackArriveAtDestination => 'Llega a tu destino';

  @override
  String get trackOpenInMaps => 'Navegar en Google Maps';

  @override
  String get trackClose => 'Cerrar';

  @override
  String get paywallTier2Title => 'Obtén tu línea de negocio';

  @override
  String get paywallPerkBusinessLine =>
      'Un número de negocio dedicado que escribe a tus clientes por ti';

  @override
  String get paywallPerkAutoReply => 'Responde, agenda y confirma solo, 24/7';

  @override
  String get paywallPerkEarnings => 'Panel de ingresos, facturación y pagos';

  @override
  String get paywallPerkReferrals => 'Soporte prioritario para tu negocio';

  @override
  String get paywallTier2UsOnly =>
      'Workforce está disponible solo para profesionales en EE.UU.';

  @override
  String get earningsTitle => 'Ingresos';

  @override
  String get earningsToday => 'Hoy';

  @override
  String get earningsWeek => 'Esta semana';

  @override
  String get earningsMonth => 'Este mes';

  @override
  String get earningsYear => 'Este año';

  @override
  String get earningsAllTime => 'Todo';

  @override
  String get earningsPaid => 'Cobrado';

  @override
  String get earningsOutstanding => 'Pendiente';

  @override
  String earningsJobsPaid(int count) {
    return '$count facturas cobradas';
  }

  @override
  String get earningsEmpty =>
      'Aún no hay ingresos. Las facturas pagadas aparecen aquí.';

  @override
  String get earningsAvgInvoice => 'Factura prom.';

  @override
  String get referralsTitle => 'Invita a un pro';

  @override
  String get referralsBody =>
      'Comparte tu código e invita a un pro de confianza a Hometown Workforce.';

  @override
  String referralsReward(int referredDays, int rewardDays, int maxRewards) {
    return 'Ellos reciben $referredDays días gratis de Workforce. Tú ganas $rewardDays días gratis por cada uno que se suscriba, hasta $maxRewards.';
  }

  @override
  String referralsProgress(int successful, int pending) {
    return '$successful suscritos · $pending pendientes';
  }

  @override
  String get referralsYourCode => 'Tu código';

  @override
  String get referralsShare => 'Compartir invitación';

  @override
  String get referralsCopied => 'Código copiado';

  @override
  String get referralsScanTitle => 'Escanea para unirte';

  @override
  String get navEarnings => 'Ingresos';

  @override
  String get navReferrals => 'Invita a un pro';

  @override
  String get promoRedeemRow => 'Canjear un código';

  @override
  String get promoRedeemTitle => 'Canjear código promocional';

  @override
  String get promoRedeemHint => 'Ingresa el código';

  @override
  String get promoRedeemAction => 'Canjear';

  @override
  String get promoRedeemSignInFirst => 'Inicia sesión para canjear un código.';

  @override
  String promoRedeemSuccess(int days) {
    return '¡$days días gratis de Workforce agregados!';
  }

  @override
  String get feedbackRow => 'Enviar comentarios';

  @override
  String get feedbackTitle => 'Enviar comentarios';

  @override
  String get feedbackTypeBug => 'Error';

  @override
  String get feedbackTypeSuggestion => 'Sugerencia';

  @override
  String get feedbackHint => 'Cuéntanos qué pasó o qué te gustaría';

  @override
  String get feedbackAttach => 'Adjuntar captura';

  @override
  String get feedbackAttached => 'Captura adjuntada';

  @override
  String get feedbackSend => 'Enviar';

  @override
  String get feedbackSent => '¡Gracias! Tus comentarios se enviaron.';

  @override
  String get feedbackFailed =>
      'No se pudieron enviar tus comentarios. Inténtalo de nuevo.';

  @override
  String get leadTimeLabel => 'Anticipación mínima para agendar';

  @override
  String get leadTimeHelp =>
      'Con cuánta anticipación deben agendar los clientes';

  @override
  String get leadTimeDefault => 'Predeterminado (4 días hábiles)';

  @override
  String leadTimeHours(int hours) {
    return '$hours horas';
  }

  @override
  String leadTimeDays(int days) {
    return '$days días';
  }

  @override
  String get leadTimeOneDay => '1 día';

  @override
  String get magicLinkScan => 'Escanea para subir fotos';

  @override
  String get onboardingProfileTitle => 'Configura tu trabajo';

  @override
  String get onboardingProfileBody =>
      'Ayuda a estimar trabajos con precisión. Puedes cambiarlo cuando quieras.';

  @override
  String get onboardingHourlyRate => 'Tu tarifa por hora';

  @override
  String get onboardingTrades => '¿A qué te dedicas?';

  @override
  String get onboardingContinue => 'Continuar';

  @override
  String get tradePainting => 'Pintura';

  @override
  String get tradePlumbing => 'Plomería';

  @override
  String get tradeElectrical => 'Electricidad';

  @override
  String get tradeLandscaping => 'Jardinería';

  @override
  String get tradeHandyman => 'Mantenimiento';

  @override
  String get tradeCleaning => 'Limpieza';

  @override
  String get tradeCarpentry => 'Carpintería';

  @override
  String get tradeHvac => 'HVAC';

  @override
  String get tradeRoofing => 'Techos';

  @override
  String get tradeFlooring => 'Pisos';

  @override
  String get notifSettingsTitle => 'Notificaciones';

  @override
  String get notifChannels => 'Sobre qué te avisamos';

  @override
  String get notifQuietHours => 'Horas de silencio';

  @override
  String get notifQuietHoursBody =>
      'Retiene las notificaciones fuera de tu horario y las entrega cuando empieza tu día. No se pierde nada. Las alarmas y los avisos de un trabajo en curso siguen llegando.';

  @override
  String get notifQuietFrom => 'Desde';

  @override
  String get notifQuietTo => 'Hasta';

  @override
  String get notifQuietFollowsHours => 'Seguir mis horas de trabajo';

  @override
  String get notifQuietFollowsHoursBody =>
      'Desde una hora después de terminar hasta una hora antes de empezar, según las horas de tu disponibilidad.';

  @override
  String get notifChMessages => 'Mensajes';

  @override
  String get notifChAppointments => 'Citas';

  @override
  String get notifChAlarms => 'Alarmas pre-trabajo';

  @override
  String get notifChAiActions => 'Acciones automáticas';

  @override
  String get notifChSocial => 'Social';

  @override
  String get notifChAccount => 'Cuenta';

  @override
  String get notifChDigest => 'Resumen semanal';

  @override
  String get settingsNotifications => 'Notificaciones';

  @override
  String get socialTabPortfolio => 'Portafolio';

  @override
  String get socialTabFeed => 'Feed';

  @override
  String get socialTabLeaderboard => 'Ranking';

  @override
  String get leaderboardTitle => 'Ranking local';

  @override
  String get leaderboardBody =>
      'Top profesionales de tu zona por trabajos completados, tiempo de respuesta y calificación.';

  @override
  String get leaderboardYourRank => 'Tu posición';

  @override
  String leaderboardJobsDone(int count) {
    return '$count trabajos completados';
  }

  @override
  String get leaderboardComingSoon =>
      'El ranking se activa cuando más profesionales se unan a tu zona.';

  @override
  String get leaderboardThisMonth => 'Este mes';

  @override
  String get conflictTitle => 'Tu cambio fue sobrescrito';

  @override
  String get conflictBody =>
      'Alguien lo actualizó desde otro dispositivo. Reaplica tu edición encima o descártala.';

  @override
  String get conflictReapply => 'Reaplicar la mía';

  @override
  String get conflictDiscard => 'Descartar';

  @override
  String get conflictReapplied => 'Tu edición se reaplicó';

  @override
  String get settingsClearData => 'Borrar datos locales';

  @override
  String get settingsClearDataConfirm =>
      'Esto elimina todos los trabajos, clientes, mensajes y demás datos guardados en este dispositivo. Los datos sincronizados con tu cuenta quedan a salvo y se vuelven a descargar al iniciar sesión. ¿Continuar?';

  @override
  String get settingsClearDataDone => 'Datos locales borrados';

  @override
  String get settingsClearDataFailed =>
      'No se pudieron borrar los datos locales. Inténtalo de nuevo.';

  @override
  String get leaderboardStatThisMonth => 'Este mes';

  @override
  String get leaderboardStatLifetime => 'Trabajos totales';

  @override
  String get leaderboardStatRating => 'Calif. prom.';

  @override
  String get leaderboardStatResponse => 'Respuesta';

  @override
  String get splashTagline =>
      'El kit de bolsillo para profesionales de servicios';

  @override
  String get invoicePdfTitle => 'FACTURA';

  @override
  String get invoicePdfBillTo => 'FACTURAR A';

  @override
  String get invoicePdfIssued => 'Emitida';

  @override
  String get invoicePdfDue => 'Vence';

  @override
  String get invoicePdfStatus => 'Estado';

  @override
  String get invoicePdfSubtotal => 'Subtotal';

  @override
  String get invoicePdfDiscount => 'Descuento';

  @override
  String get invoicePdfTax => 'Impuesto';

  @override
  String get invoicePdfTotal => 'Total';

  @override
  String get invoicePdfNotes => 'NOTAS';

  @override
  String invoicePdfFooterThankYou(String business) {
    return 'Gracias por su preferencia · $business';
  }

  @override
  String get estimatePdfTitle => 'COTIZACIÓN';

  @override
  String get estimatePdfPreparedFor => 'PREPARADO PARA';

  @override
  String get estimatePdfIssued => 'Emitida';

  @override
  String get estimatePdfStatus => 'Estado';

  @override
  String get estimatePdfScopeOfWork => 'ALCANCE DEL TRABAJO';

  @override
  String get estimatePdfMaterials => 'Materiales y suministros';

  @override
  String get estimatePdfLabor => 'Mano de obra';

  @override
  String get estimatePdfEstimatedTotal => 'Total estimado';

  @override
  String get estimatePdfDisclaimer =>
      'Esto es una cotización. El precio final puede variar según el alcance y las condiciones del sitio. Los materiales, la mano de obra y una tarifa de servicio estándar están incluidos en el total anterior.';

  @override
  String estimatePdfFooterPreparedBy(String business) {
    return 'Preparado por $business · Hometown Workforce';
  }

  @override
  String get ratePromptTitle => '¿Te gusta Hometown Workforce?';

  @override
  String get ratePromptBody =>
      'Una calificación rápida ayuda a que más profesionales encuentren la app.';

  @override
  String get ratePromptRate => 'Calificar';

  @override
  String get ratePromptNever => 'No mostrar de nuevo';

  @override
  String get ratePromptLater => 'Después';

  @override
  String get notifNudgeText =>
      'Las notificaciones están apagadas: podrías perderte textos y trabajos nuevos.';

  @override
  String get notifNudgeEnable => 'Activar';

  @override
  String get threadFilterNoAppt => 'Trabajos pendientes';

  @override
  String get threadFilterCompleted => 'Completados';

  @override
  String get threadFilterSms => 'SMS';

  @override
  String get threadFilterPinned => 'Fijados';

  @override
  String get threadSortName => 'Nombre';

  @override
  String get threadSortFirstAppt => 'Primera cita';

  @override
  String get threadSortLastAppt => 'Última cita';

  @override
  String get threadSortAsc => 'Ascendente';

  @override
  String get threadSortDesc => 'Descendente';

  @override
  String blockedProLabel(String id) {
    return 'Profesional #$id';
  }

  @override
  String get estimateDeleted => 'Cotización eliminada';

  @override
  String get menuSupportEmail => 'Escríbenos: support@wfskills.com';

  @override
  String get selfBookHint =>
      'Escribe a este número desde tu teléfono para agendar trabajos. El asistente sabe que eres tú.';

  @override
  String get messengerSelfBook => 'Agendar mi propio trabajo por texto';

  @override
  String get selfBookDraft =>
      'Agenda [servicio] para [cliente] el [día] a las [hora], \$[precio]';

  @override
  String get phoneSelfBookTitle => 'Agenda tus propios trabajos por texto';

  @override
  String get phoneSelfBookBody =>
      'Textea tu línea de negocio desde tu teléfono personal y el asistente te reconoce: sin preguntas de cliente, sin anticipación mínima, directo a tu agenda. Prueba: \"Agenda una limpieza de canaletas para Anna Pérez el viernes a las 9am, \$150\".';

  @override
  String get navAgenda => 'Agenda';

  @override
  String get commonSearch => 'Buscar';

  @override
  String get scheduleSearchHint => 'Busca trabajos, dirección, notas';

  @override
  String get scheduleFilterAll => 'Todos';

  @override
  String get scheduleOverlapBadge => 'Se encima';

  @override
  String scheduleOverlapWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trabajos se enciman',
      one: '1 trabajo se encima con otro',
    );
    return '$_temp0';
  }

  @override
  String scheduleEndsAt(String time) {
    return 'termina $time';
  }

  @override
  String get jobDuration => 'Duración';

  @override
  String get jobDuration1h => '1 hora';

  @override
  String get jobDuration2h => '2 horas';

  @override
  String get jobDurationHalfDay => 'Medio día';

  @override
  String get jobDurationFullDay => 'Día completo';

  @override
  String get jobDurationCustom => 'Personalizado';

  @override
  String get scheduleOverlapView => 'Ver';

  @override
  String get scheduleOverlapShowAll => 'Ver todos';

  @override
  String get clientSheetTitle => 'Cliente y trabajos';

  @override
  String get clientSheetViewCustomer => 'Ver cliente';

  @override
  String get clientSheetNoPhone => 'Esta conversación no tiene teléfono';

  @override
  String get clientSheetNoJobs =>
      'Todavía no hay trabajos en esta conversación';

  @override
  String get clientSheetNoTime => 'Sin hora';

  @override
  String get clientSheetNotSynced =>
      'Este trabajo aún no llega a este teléfono. Podrás editarlo aquí en cuanto se sincronice.';

  @override
  String get customerViewTitle => 'Lo que ve el cliente';

  @override
  String get customerViewLaborOnly => 'Ellos compran el material';

  @override
  String get customerViewWithMaterials => 'Nosotros lo recogemos';

  @override
  String customerViewPickupNote(int pct) {
    return 'La diferencia es el material más $pct% por el viaje.';
  }

  @override
  String get howToGuideButton => 'Guía del trabajo';

  @override
  String get howToGuideTitle => 'Cómo se hace este trabajo';

  @override
  String get howToGuideEmpty => 'Llena el trabajo y toca Guía del trabajo.';

  @override
  String get howToGuideBreakdown => 'Cómo se calculó el precio';

  @override
  String get howToGuidePriceApplied => 'Estimado actualizado';

  @override
  String get howToGuideNeedMore =>
      'Agrega un poco más de detalle e inténtalo otra vez.';

  @override
  String get howToGuideFailed =>
      'No se pudo escribir la guía. Inténtalo en un momento.';

  @override
  String get addOnsTitle => 'Complementos';

  @override
  String get addOnsSubtitle => 'Activa lo que tu negocio necesita.';

  @override
  String get addOnsEmpty => 'Todavía no hay complementos disponibles.';

  @override
  String get addOnsLoadFailed =>
      'No pudimos cargar los complementos. Desliza hacia abajo para intentarlo de nuevo.';

  @override
  String get addOnsFree => 'Gratis';

  @override
  String addOnsPerMonth(String price) {
    return '$price al mes';
  }

  @override
  String addOnsCreditsIncluded(String credits) {
    return 'Incluye $credits créditos al mes';
  }

  @override
  String get addOnsTurnOn => 'Activar';

  @override
  String get addOnsTurnOff => 'Desactivar';

  @override
  String get addOnsOn => 'Activo';

  @override
  String get addOnsSubscribe => 'Suscribirme';

  @override
  String get addOnsIncludedInPlan => 'Incluido en tu plan';

  @override
  String get addOnsEveryAccount => 'Todas las cuentas';

  @override
  String get addOnsPartOfPro => 'Parte de Pro';

  @override
  String get addOnsPartOfWorkforce => 'Parte de Workforce';

  @override
  String get addOnsSeePlans => 'Ver planes';

  @override
  String addOnsTurnedOn(String name) {
    return '$name está activo.';
  }

  @override
  String addOnsTurnedOff(String name) {
    return '$name está desactivado.';
  }

  @override
  String get addOnsActionFailed =>
      'No funcionó. Inténtalo de nuevo en un momento.';

  @override
  String addOnsNeedsSubscription(String name) {
    return '$name necesita una suscripción. Puedes suscribirte en la web.';
  }

  @override
  String get settingsAddOns => 'Complementos';

  @override
  String get forcedUpdateTitle => 'Actualiza Hometown';

  @override
  String get forcedUpdateBody =>
      'Esta versión de la app ya no funciona. Actualízala para seguir.';

  @override
  String get forcedUpdateAction => 'Actualizar';

  @override
  String get assistantUnavailableTitle => 'El asistente está apagado';

  @override
  String get assistantUnavailableBody =>
      'Esta instalación no tiene asistente. Puedes hacerlo a mano.';

  @override
  String get featureLockedTitle => 'No está incluido en tu plan';

  @override
  String get featureLockedBody =>
      'Abre los complementos para ver qué lo activa.';

  @override
  String get featureLockedAction => 'Ver complementos';

  @override
  String get referJobCommission => 'Tu comisión';

  @override
  String referJobCommissionValue(String percent) {
    return '$percent% del trabajo';
  }

  @override
  String get referJobCommissionHint =>
      'El pro que tome el trabajo te la paga cuando le paguen su factura.';

  @override
  String referralInboxCommission(String percent) {
    return 'Pide el $percent% de lo que te paguen';
  }

  @override
  String get referralInboxNoCommission => 'Sin comisión';

  @override
  String get settlementsTitle => 'Pagos por referidos';

  @override
  String settlementsYouOwe(String amount) {
    return 'Debes $amount';
  }

  @override
  String settlementsOwedToYou(String amount) {
    return 'Te deben $amount';
  }

  @override
  String settlementsDue(String date) {
    return 'Vence el $date';
  }

  @override
  String settlementsSettled(String date) {
    return 'Pagado el $date';
  }

  @override
  String get settlementsPay => 'Pagar en el portal';

  @override
  String get settlementsOpenPortal => 'Abrir en el portal';

  @override
  String get settingsProposeService => 'Proponer un servicio';

  @override
  String get settingsProposeServiceHint =>
      'Un servicio al que aún no le ponemos precio';

  @override
  String get settingsApiKey => 'Llave personal de API';

  @override
  String get settingsApiKeyHint => 'Créala y revócala en el portal';

  @override
  String get proposeServiceTitle => 'Proponer un servicio';

  @override
  String get proposeServiceIntro =>
      'Dinos un servicio que ofreces y que aún no tiene precio con nosotros. Le ponemos precio para tu zona y te escribimos cuando esté listo.';

  @override
  String get proposeServiceLoadFailed =>
      'No pudimos cargar el formulario. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get proposeServiceName => 'Nombre del servicio';

  @override
  String get proposeServiceNameHint => 'Instalar protector de canaletas';

  @override
  String get proposeServiceNameRequired => 'Ponle nombre al servicio.';

  @override
  String get proposeServiceTrade => 'Oficio';

  @override
  String get proposeServiceTradeRequired => 'Elige el oficio al que pertenece.';

  @override
  String get proposeServiceUnit => 'Se cobra por';

  @override
  String get proposeServiceUnitJob => 'Trabajo';

  @override
  String get proposeServiceUnitHour => 'Hora';

  @override
  String get proposeServiceUnitEach => 'Pieza';

  @override
  String get proposeServiceUnitRoom => 'Cuarto';

  @override
  String get proposeServiceUnitSqFt => 'Pie cuadrado';

  @override
  String get proposeServiceUnitLinearFoot => 'Pie lineal';

  @override
  String get proposeServiceRegions => 'Dónde';

  @override
  String get proposeServiceRegionsRequired => 'Elige al menos un lugar.';

  @override
  String get proposeServiceSend => 'Enviar propuesta';

  @override
  String get proposeServiceSent =>
      'Enviada. Te escribimos cuando tenga precio.';

  @override
  String get proposeServiceMine => 'Tus propuestas';

  @override
  String get proposeServicePending => 'En revisión';

  @override
  String get proposeServiceApproved => 'Disponible';

  @override
  String get proposeServiceDeclined => 'No agregado';

  @override
  String get estimateEditLabor => 'Editar mano de obra';

  @override
  String get estimateEditMarkup => 'Editar margen';

  @override
  String get estimateLaborAmount => 'Total de mano de obra';

  @override
  String get estimateMarkupOnMaterials => 'Margen sobre materiales';

  @override
  String estimateMarketRange(String range) {
    return 'Rango de mercado $range';
  }

  @override
  String get navStore => 'Tienda';

  @override
  String get qaHowTo => 'Guías';

  @override
  String get homeHoldHint =>
      'Mantén presionada una herramienta para ordenar tu inicio';

  @override
  String get homeEditTitle => 'Ordena tu inicio';

  @override
  String get homeEditHint =>
      'Arrastra para cambiar el orden. Nuevo trabajo y la tienda siempre se quedan.';

  @override
  String get homeEditAddBack => 'Volver a agregar';

  @override
  String homeEditRemove(String name) {
    return 'Quitar $name del inicio';
  }

  @override
  String get homeEditSaved => 'Tu inicio quedó guardado';

  @override
  String get homeEditFailed =>
      'No se pudo guardar tu inicio. Revisa tu conexión e inténtalo otra vez.';

  @override
  String get gateAddOnTitle => 'Consíguela en la tienda';

  @override
  String get gateAddOnBody =>
      'Compra esta herramienta una vez y es tuya, o tenla con un plan.';

  @override
  String get gateAddOnCta => 'Abrir la tienda';

  @override
  String addOnsOnce(String price) {
    return '$price una vez';
  }

  @override
  String addOnsAiPerMonth(String price) {
    return 'IA $price al mes';
  }

  @override
  String addOnsBuy(String price) {
    return 'Comprar por $price';
  }

  @override
  String get addOnsAddAi => 'Agregar la IA';

  @override
  String get addOnsAiOn => 'IA activa';

  @override
  String get addOnsComingSoon => 'Muy pronto';

  @override
  String get addOnsOwned => 'Pagada una vez, tuya para siempre';

  @override
  String get addOnsCheckoutHint =>
      'Pagas en el sitio de Hometown. Regresa aquí cuando termines.';

  @override
  String get textsOpen => 'Abrir mensajes';

  @override
  String get textsPickTitle => '¿Cuál conversación es?';

  @override
  String get textsPickHint =>
      'Elige la conversación una vez y este botón la abrirá desde ahora.';

  @override
  String textsPickHintFor(String name) {
    return 'No encontramos una conversación con el número de $name. Elígela una vez y este botón la abrirá desde ahora.';
  }

  @override
  String get textsPickLikely => 'Probables';

  @override
  String get textsPickAll => 'Todos los mensajes';

  @override
  String get textsPickNew => 'Empezar un mensaje nuevo';
}
