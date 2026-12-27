// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get touchControl => 'Toque';

  @override
  String get motionControl => 'Movimiento';

  @override
  String get startGame => 'Iniciar juego';

  @override
  String get customGame => 'Personalizado';

  @override
  String get randomGame => 'Aleatorio';

  @override
  String get categories => 'Categorias';

  @override
  String get cancel => 'Cancelar';

  @override
  String get categoriesInfo =>
      'Selecciona las categorias que quieras tocando una categoria especifica abajo. Si no se selecciona ninguna categoria, se usara una seleccion aleatoria.';

  @override
  String get selectGameDuration => 'Selecciona la duracion del juego';

  @override
  String get settings => 'Configuracion';

  @override
  String get selectControlsForGame =>
      'Selecciona los controles que usaras durante el juego';

  @override
  String get selectLanguage => 'Selecciona el idioma';

  @override
  String get noSound => 'Sin sonido';

  @override
  String get withSound => 'Con sonido';

  @override
  String get enableSoundEffect =>
      'Activa el efecto de sonido en cada respuesta';

  @override
  String get enableDescription =>
      'Muestra descripciones utiles durante el juego';

  @override
  String get off => 'Apagado';

  @override
  String get on => 'Encendido';

  @override
  String get back => 'Atras';

  @override
  String get shareYourOpinion =>
      'Comparte tu opinion sobre Associations con nosotros!';

  @override
  String get yourVoiceMatters => 'Tu voz es muy importante para nosotros!';

  @override
  String get bestExperience =>
      'Queremos que jugar Associations sea la mejor experiencia posible para ti y tu grupo. Por eso tu opinion sincera es muy importante para nosotros.';

  @override
  String get whatCanYouSuggest => 'Que puedes sugerirnos?';

  @override
  String get suggestionsExamples =>
      'Ya sea agregar nuevas categorias, mejorar conceptos existentes, correcciones o ideas para funciones nuevas, te escuchamos con atencion.';

  @override
  String get feedbackHint =>
      'Describe tu sugerencia, problema o critica constructiva; por ejemplo: \'Agreguen una nueva categoria de Personas famosas...\'';

  @override
  String get sendSuggestion => 'Enviar sugerencia';

  @override
  String get successfullySent => 'Enviado correctamente.';

  @override
  String get errorSendingFeedback => 'Error al enviar comentarios';

  @override
  String get gameStartsSoon =>
      'El juego empieza pronto\nSostén el telefono a la altura de la cabeza';

  @override
  String get tiltInstructions =>
      'Inclina HACIA ADELANTE para CORRECTO,\no HACIA ATRAS para INCORRECTO.';

  @override
  String get touchInstructions =>
      'Pulsa VERDE para CORRECTO,\no ROJO para INCORRECTO.';

  @override
  String get correct => 'Correcto';

  @override
  String get incorrect => 'Incorrecto';

  @override
  String get report => 'Reportar';

  @override
  String get reportAssociationError => 'Reportar error en la asociacion:';

  @override
  String get reportErrorHint =>
      'Describe cual es el problema; por ejemplo: nombre incorrecto, categoria incorrecta, error tipografico...';

  @override
  String get send => 'Enviar';

  @override
  String get errorReportSuccess =>
      'Error en la asociacion reportado correctamente';

  @override
  String get errorReportFailed => 'Error al enviar el reporte';

  @override
  String get rateOurGame => 'Califica nuestro juego';

  @override
  String get rateGameHint =>
      'Dinos que esta mal y ayudanos a solucionarlo juntos.\nIntenta enviarnos una critica constructiva o sugerencia para mejorar nuestra solucion.';

  @override
  String get cancelAction => 'Cancelar';

  @override
  String get continueAction => 'Continuar';

  @override
  String get submit => 'Enviar';

  @override
  String get errorOccurred => 'Ocurrio un error!';

  @override
  String get selectGameTime => 'Selecciona la duracion del juego';

  @override
  String get errorInAssociation =>
      'Si notas un error en el nombre de una asociacion o una categoria inapropiada, reportalo pulsando el boton \'Reportar\'.';

  @override
  String get noDataFound => 'No se encontraron datos...';

  @override
  String get loadingDataTitle => 'Espera por favor';

  @override
  String get loadingDataMessage =>
      'Estamos cargando todas las asociaciones y categorias. Ten paciencia.';

  @override
  String get loadingDataDuration => 'Esto puede tardar hasta un minuto.';

  @override
  String get adPrivacy => 'Privacidad de anuncios';

  @override
  String get gameReminders => 'Recordatorios para jugar';

  @override
  String get reminderChannelName => 'Recordatorios';

  @override
  String get reminderChannelDescription =>
      'Un recordatorio tras unos días sin jugar';

  @override
  String get reminderTitle1 => '¿Hora de jugar a Associations?';

  @override
  String get reminderBody1 => 'Reúne a tus amigos y jugad una ronda.';

  @override
  String get reminderTitle2 => '¿Una ronda rápida?';

  @override
  String get reminderBody2 => 'Solo necesitas tu móvil y unos cuantos amigos.';

  @override
  String get reminderTitle3 => 'Associations te espera cuando quieras';

  @override
  String get reminderBody3 =>
      'Elige tus categorías y empieza una ronda cuando te apetezca.';

  @override
  String get otherGameLabel => 'Nuestro nuevo juego';

  @override
  String get otherGamePlay => 'Pruébalo';

  @override
  String get locked => 'Bloqueada';

  @override
  String openUntil(Object time) {
    return 'hasta las $time';
  }

  @override
  String lockedCategoriesInfo(Object hours) {
    return 'Mira un anuncio para desbloquear una categoría durante $hours horas.';
  }

  @override
  String unlockText(Object hours) {
    return 'Mira un anuncio hasta el final y esta categoría quedará desbloqueada durante $hours horas.';
  }

  @override
  String unlockButton(Object hours) {
    return 'Desbloquear $hours horas';
  }

  @override
  String get unlockNoAd =>
      'Ahora no hay ningún anuncio disponible. Comprueba tu conexión a internet e inténtalo de nuevo.';

  @override
  String get unlockClosedEarly =>
      'El anuncio se cerró antes de terminar, así que la categoría sigue bloqueada.';
}
