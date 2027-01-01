// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'BuildFlow';

  @override
  String get appTagline => 'Фото-отчёты со стройки';

  @override
  String get onboardingProjectsTitle => 'Все объекты в одном месте';

  @override
  String get onboardingProjectsBody =>
      'Директор видит все объекты компании, а прораб и строитель — только те, где работают сами.';

  @override
  String get onboardingReportsTitle => 'Отчёт с фото прямо с объекта';

  @override
  String get onboardingReportsBody =>
      'Прораб отправляет отчёт за день с фотографиями, и директор сразу его видит.';

  @override
  String get onboardingChatTitle => 'Чат по каждому объекту';

  @override
  String get onboardingChatBody =>
      'Директор и команда объекта общаются прямо в приложении, а не в WhatsApp.';

  @override
  String get onboardingSkip => 'Пропустить';

  @override
  String get onboardingStart => 'Начать';

  @override
  String onboardingPageLabel(int page, int count) {
    return 'Страница $page из $count';
  }

  @override
  String get loginTitle => 'Вход';

  @override
  String get email => 'Электронная почта';

  @override
  String get password => 'Пароль';

  @override
  String get fullName => 'Имя и фамилия';

  @override
  String get loginButton => 'Войти';

  @override
  String get hasAccount => 'Уже есть аккаунт?';

  @override
  String get haveInviteCode => 'Есть код приглашения?';

  @override
  String get joinTitle => 'Вход по приглашению';

  @override
  String get joinSubtitle => 'Роль и компанию задаёт код от директора';

  @override
  String get inviteCodeFieldHint => '6 символов, например K7M2QX';

  @override
  String get joinButton => 'Присоединиться';

  @override
  String get forgotPassword => 'Забыли пароль?';

  @override
  String get resetTitle => 'Новый пароль';

  @override
  String get resetSubtitle =>
      'Пришлём на почту код, с ним вы зададите новый пароль';

  @override
  String get sendResetCode => 'Получить код';

  @override
  String resetCodeSent(String email) {
    return 'Код отправлен на $email. Если письма нет, проверьте «Спам»';
  }

  @override
  String get resetCode => 'Код из письма';

  @override
  String get resetCodeHint => '6–8 цифр';

  @override
  String get validationResetCodeRequired => 'Введите код из письма';

  @override
  String get validationResetCodeInvalid => 'Код — это 6–8 цифр из письма';

  @override
  String get newPassword => 'Новый пароль';

  @override
  String get savePasswordButton => 'Сохранить и войти';

  @override
  String get resendResetCode => 'Отправить код ещё раз';

  @override
  String resendResetCodeIn(int seconds) {
    return 'Отправить ещё раз через $seconds с';
  }

  @override
  String get changeEmail => 'Другой email';

  @override
  String get backToLogin => 'Вернуться ко входу';

  @override
  String get validationInviteCodeRequired => 'Введите код приглашения';

  @override
  String get emailHint => 'example@mail.com';

  @override
  String get passwordHint => 'Минимум 6 символов';

  @override
  String get validationEmailRequired => 'Введите электронную почту';

  @override
  String get validationEmailInvalid => 'Некорректный адрес почты';

  @override
  String get validationPasswordRequired => 'Введите пароль';

  @override
  String get validationPasswordShort => 'Минимум 6 символов';

  @override
  String get validationNameRequired => 'Введите имя';

  @override
  String get logoutConfirm => 'Вы уверены, что хотите выйти?';

  @override
  String get navProjects => 'Объекты';

  @override
  String get navTeam => 'Команда';

  @override
  String get navReports => 'Отчёты';

  @override
  String get navNewReport => 'Отчёт';

  @override
  String get navProfile => 'Профиль';

  @override
  String get projectsTitle => 'Объекты';

  @override
  String get newProject => 'Новый объект';

  @override
  String get editProject => 'Редактировать';

  @override
  String get projectName => 'Название';

  @override
  String get projectNameHint => 'ЖК «Ала-Тоо»';

  @override
  String get projectAddress => 'Адрес';

  @override
  String get projectAddressHint => 'ул. Боконбаева, 123';

  @override
  String get projectStatus => 'Статус';

  @override
  String get statusActive => 'В работе';

  @override
  String get statusPaused => 'На паузе';

  @override
  String get statusFinished => 'Сдан';

  @override
  String get noProjects => 'Нет объектов';

  @override
  String get noProjectsHint => 'Добавьте свой первый строительный объект';

  @override
  String get projectSaved => 'Объект сохранён';

  @override
  String get assignedForemen => 'Назначенные прорабы';

  @override
  String get validationProjectName => 'Введите название объекта';

  @override
  String get validationProjectAddress => 'Введите адрес';

  @override
  String get teamTitle => 'Команда';

  @override
  String get inviteForeman => 'Пригласить прораба';

  @override
  String get inviteCodeTitle => 'Код приглашения';

  @override
  String get inviteCodeHint =>
      'Код действует 7 дней и подходит для одного входа';

  @override
  String get copyCode => 'Скопировать';

  @override
  String get shareCode => 'Поделиться';

  @override
  String get codeCopied => 'Код скопирован';

  @override
  String get noTeamMembers => 'Нет участников';

  @override
  String get noTeamMembersHint => 'Пригласите прорабов в команду';

  @override
  String get assignToProject => 'Назначить на объект';

  @override
  String get removeFromProject => 'Убрать с объекта';

  @override
  String get reportsTitle => 'Отчёты';

  @override
  String get newReportTitle => 'Новый отчёт';

  @override
  String get selectProject => 'Выберите объект';

  @override
  String get addPhotos => 'Добавить фото';

  @override
  String get takePhoto => 'Камера';

  @override
  String get fromGallery => 'Галерея';

  @override
  String get photoPickError => 'Не удалось выбрать фото';

  @override
  String get cameraAccessDenied =>
      'Нет доступа к камере. Его можно включить в настройках приложения';

  @override
  String get photoAccessDenied =>
      'Нет доступа к фото. Его можно включить в настройках приложения';

  @override
  String get openSettings => 'Настройки';

  @override
  String get reportDescription => 'Описание работ';

  @override
  String get reportDescriptionHint => 'Что было сделано сегодня?';

  @override
  String get sendReport => 'Отправить отчёт';

  @override
  String get sending => 'Отправка...';

  @override
  String get reportSent => 'Отчёт отправлен!';

  @override
  String get reportSentHint => 'Владелец увидит ваш отчёт';

  @override
  String get noReports => 'Нет отчётов';

  @override
  String get noReportsHint => 'Отчёты за этот объект появятся здесь';

  @override
  String get noReportToday => 'Нет отчёта';

  @override
  String get draft => 'Черновик';

  @override
  String get draftsTitle => 'Черновики';

  @override
  String get retryUpload => 'Повторить';

  @override
  String get deleteDraft => 'Удалить черновик';

  @override
  String photosCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count фото',
      few: '$count фото',
      one: '1 фото',
    );
    return '$_temp0';
  }

  @override
  String get stepProject => 'Объект';

  @override
  String get stepPhotos => 'Фото';

  @override
  String get stepDescription => 'Описание';

  @override
  String get stepSend => 'Отправка';

  @override
  String get maxPhotos => 'Максимум 5 фото';

  @override
  String get photoRequired => 'Добавьте хотя бы 1 фото';

  @override
  String get descriptionRequired => 'Добавьте описание';

  @override
  String get todayLabel => 'Сегодня';

  @override
  String get yesterdayLabel => 'Вчера';

  @override
  String reportBy(String name) {
    return 'Отчёт от $name';
  }

  @override
  String photoOf(int current, int total) {
    return 'Фото $current из $total';
  }

  @override
  String get profileTitle => 'Профиль';

  @override
  String get roleOwner => 'Директор';

  @override
  String get roleForeman => 'Прораб';

  @override
  String get roleWorker => 'Строитель';

  @override
  String get darkTheme => 'Тёмная тема';

  @override
  String get logout => 'Выйти';

  @override
  String appVersion(String version) {
    return 'Версия $version';
  }

  @override
  String get retry => 'Повторить';

  @override
  String get cancel => 'Отмена';

  @override
  String get save => 'Сохранить';

  @override
  String get delete => 'Удалить';

  @override
  String get edit => 'Редактировать';

  @override
  String get close => 'Закрыть';

  @override
  String get done => 'Готово';

  @override
  String get next => 'Далее';

  @override
  String get back => 'Назад';

  @override
  String get loading => 'Загрузка...';

  @override
  String get errorNetwork => 'Ошибка сети. Проверьте подключение';

  @override
  String get errorTimeout => 'Сервер долго не отвечает. Попробуйте ещё раз';

  @override
  String get errorServer => 'Сервер недоступен. Попробуйте позже';

  @override
  String get errorInvalidCredentials => 'Неверный email или пароль';

  @override
  String get errorEmailTaken => 'Пользователь с таким email уже существует';

  @override
  String get errorInvalidInviteCode =>
      'Код приглашения неверный, уже использован или истёк';

  @override
  String get errorInvalidResetCode =>
      'Код неверный или устарел. Запросите новый';

  @override
  String get errorSessionExpired => 'Сессия истекла. Войдите снова';

  @override
  String get errorAccountDisabled =>
      'Доступ закрыт. Обратитесь к директору компании';

  @override
  String get errorForbidden => 'Недостаточно прав для этого действия';

  @override
  String get errorNotFound => 'Данные не найдены. Возможно, их удалили';

  @override
  String get errorValidation => 'Проверьте введённые данные';

  @override
  String get errorTooManyRequests =>
      'Слишком много попыток. Подождите минуту и попробуйте снова';

  @override
  String get errorPhotoProcessing =>
      'Не удалось обработать фото. Попробуйте ещё раз или выберите другое';

  @override
  String get errorUnknown => 'Что-то пошло не так';

  @override
  String get configErrorTitle => 'Сборка настроена неверно';

  @override
  String get configErrorHint =>
      'Соберите приложение заново с адресом сервера. Подробности для разработчика:';

  @override
  String get offlineBanner => 'Нет подключения к интернету';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get yes => 'Да';

  @override
  String get no => 'Нет';

  @override
  String get today => 'Сегодня';

  @override
  String get yesterday => 'Вчера';

  @override
  String get noMembers => 'Пока нет участников';

  @override
  String get addProject => 'Добавить объект';

  @override
  String get required => 'Обязательное поле';

  @override
  String get foremenCount => 'Прорабов';

  @override
  String get inviteCode => 'Код приглашения';

  @override
  String get copy => 'Копировать';

  @override
  String get reportText => 'Описание работ';

  @override
  String get reportTextHint => 'Опишите, что было сделано сегодня...';

  @override
  String get photos => 'Фотографии';

  @override
  String get addPhoto => 'Добавить фото';

  @override
  String get noActiveProjects => 'Нет активных объектов';

  @override
  String get selectProjectHint => 'Выберите объект';

  @override
  String reportError(String reason) {
    return 'Отчёт не отправлен. $reason';
  }

  @override
  String get newReport => 'Новый отчёт';

  @override
  String get reportDetailTitle => 'Отчёт';

  @override
  String get reportNotFound => 'Отчёт не найден';

  @override
  String get projectNotFound => 'Объект не найден';

  @override
  String get projectTeam => 'Команда объекта';

  @override
  String get projectReports => 'Отчёты по объекту';

  @override
  String get editTeam => 'Изменить состав';

  @override
  String get foremen => 'Прорабы';

  @override
  String get workers => 'Строители';

  @override
  String get nobodyAssigned => 'Никто не назначен';

  @override
  String get noReportsForProject => 'По этому объекту ещё нет отчётов';

  @override
  String get statusChanged => 'Статус изменён';

  @override
  String get teamSaved => 'Состав объекта сохранён';

  @override
  String get inviteMember => 'Пригласить';

  @override
  String get inviteWho => 'Кого пригласить?';

  @override
  String get removeMember => 'Удалить из команды';

  @override
  String removeMemberConfirm(String name) {
    return 'Удалить $name из команды?';
  }

  @override
  String get memberRemoved => 'Участник удалён';

  @override
  String get quickLogin => 'Быстрый вход (демо):';

  @override
  String get noAssignedProjects => 'Вас пока не назначили ни на один объект';

  @override
  String get workersCount => 'Строителей';

  @override
  String get reportsCount => 'Отчётов';

  @override
  String greetingMorning(String name) {
    return 'Доброе утро, $name';
  }

  @override
  String greetingDay(String name) {
    return 'Добрый день, $name';
  }

  @override
  String greetingEvening(String name) {
    return 'Добрый вечер, $name';
  }

  @override
  String greetingNight(String name) {
    return 'Доброй ночи, $name';
  }

  @override
  String get summaryReportsSent => 'Отчётов сдано';

  @override
  String get summaryNewPhotos => 'Новых фото';

  @override
  String get summaryActiveProjects => 'Объектов в работе';

  @override
  String summaryWithoutReport(int count) {
    return '$count без отчёта';
  }

  @override
  String get filterAll => 'Все';

  @override
  String get progressLabel => 'Готовность';

  @override
  String percentValue(int value) {
    return '$value%';
  }

  @override
  String reportAt(String time) {
    return 'Отчёт в $time';
  }

  @override
  String get noReportForToday => 'Нет отчёта за сегодня';

  @override
  String get changeProgress => 'Изменить готовность';

  @override
  String get progressSaved => 'Готовность сохранена';

  @override
  String get more => 'Ещё';

  @override
  String get reportForToday => 'Отчёт за сегодня';

  @override
  String photoCounter(int count, int total) {
    return '$count из $total';
  }

  @override
  String get takePhotoButton => 'Сделать фото';

  @override
  String get removePhoto => 'Удалить фото';

  @override
  String get reportWhatDone => 'Что сделано';

  @override
  String get templateConcrete => 'Бетон';

  @override
  String get templateRebar => 'Армирование';

  @override
  String get templateMasonry => 'Кладка';

  @override
  String get templateMaterials => 'Нужны материалы';

  @override
  String get searchPeople => 'Поиск людей';

  @override
  String get searchPeopleField => 'Имя или фамилия';

  @override
  String get clearSearch => 'Очистить';

  @override
  String get recentPeople => 'Недавние';

  @override
  String get searchPeopleStart => 'Найдите коллегу';

  @override
  String get searchPeopleStartHint =>
      'Введите имя или фамилию, хватит первых букв';

  @override
  String get nobodyFound => 'Никого не нашли';

  @override
  String get nobodyFoundHint => 'Проверьте написание имени или фамилии';

  @override
  String get searchCompanyOnly =>
      'Поиск показывает только сотрудников вашей компании';

  @override
  String get memberProjects => 'Объекты';

  @override
  String get noSharedProjects => 'Нет общих объектов';

  @override
  String get memberNotAssigned => 'Не назначен на объекты';

  @override
  String get navChats => 'Чаты';

  @override
  String get reportHistoryTitle => 'История';

  @override
  String get chatsTitle => 'Чаты';

  @override
  String get searchChats => 'Объект или имя';

  @override
  String get chatFilterAll => 'Все';

  @override
  String get chatFilterProjects => 'Объекты';

  @override
  String get chatFilterDirect => 'Личные';

  @override
  String get noChats => 'Чатов пока нет';

  @override
  String get noChatsHint =>
      'Здесь будут чаты ваших объектов и личные переписки';

  @override
  String get noChatsFound => 'Ничего не нашли';

  @override
  String get noChatsFoundHint => 'Проверьте название объекта или имя';

  @override
  String get newDirectChat => 'Написать коллеге';

  @override
  String get chatNoMessages => 'Сообщений пока нет';

  @override
  String get chatEmptyHint => 'Напишите первое сообщение';

  @override
  String get you => 'Вы';

  @override
  String chatParticipants(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count участника',
      many: '$count участников',
      few: '$count участника',
      one: '$count участник',
    );
    return '$_temp0';
  }

  @override
  String get messageHint => 'Сообщение';

  @override
  String get sendMessage => 'Отправить';

  @override
  String get messageSending => 'Отправляется';

  @override
  String get messageSent => 'Отправлено';

  @override
  String get messageRead => 'Прочитано';

  @override
  String get messageFailed => 'Не отправлено';

  @override
  String get newMessagesBelow => 'Новые сообщения';

  @override
  String get unsupportedMessage => 'Неподдерживаемое сообщение';

  @override
  String systemMemberAdded(String name) {
    return '$name теперь в чате';
  }

  @override
  String systemMemberRemoved(String name) {
    return '$name больше не в чате';
  }

  @override
  String get formerMember => 'Бывший сотрудник';

  @override
  String get peerLeftCompany =>
      'Сотрудник больше не работает в компании, написать ему нельзя';

  @override
  String get chatUnavailable => 'Чат недоступен';

  @override
  String get chatUnavailableHint =>
      'Вас исключили из объекта, или чат больше не доступен';

  @override
  String get projectChat => 'Чат объекта';

  @override
  String get writeMessage => 'Написать';

  @override
  String photoLimitReached(int count) {
    return 'Можно добавить не больше $count фото';
  }

  @override
  String get photoProcessing => 'Фото обрабатывается';

  @override
  String get photoProcessingFailed => 'Фото не обработано';

  @override
  String photoTakenAt(String time) {
    return 'Снято $time';
  }

  @override
  String get photoTakenNotToday => 'Снято не сегодня';

  @override
  String get photoViewerClose => 'Закрыть просмотр';

  @override
  String get photoMessage => 'Фото';

  @override
  String get attachPhoto => 'Прикрепить фото';

  @override
  String get takePhotoNow => 'Сфотографировать';

  @override
  String get photoCaptionHint => 'Подпись';

  @override
  String morePhotos(int count) {
    return '+$count';
  }

  @override
  String get photoFailedBeforeSend =>
      'Одно из фото не обработано. Повторите его или уберите';

  @override
  String get photoUploading => 'Фото загружается';

  @override
  String get voiceMessage => 'Голосовое';

  @override
  String get recordVoice => 'Записать голосовое';

  @override
  String get voiceHoldToRecord => 'Удерживайте, чтобы записать';

  @override
  String get microphoneAccessDenied =>
      'Нет доступа к микрофону. Его можно включить в настройках приложения';

  @override
  String get voiceRecordFailed => 'Не удалось записать голосовое';

  @override
  String get voiceRecording => 'Идёт запись';

  @override
  String get voiceSlideToCancel => 'Влево — отмена';

  @override
  String get voiceSlideToLock => 'Вверх — запись без удержания';

  @override
  String get voiceStop => 'Остановить';

  @override
  String get voiceListen => 'Прослушать';

  @override
  String get voicePlay => 'Воспроизвести';

  @override
  String get voicePause => 'Пауза';

  @override
  String voiceSpeed(String speed) {
    return '$speed×';
  }

  @override
  String get voiceUnheard => 'Не прослушано';

  @override
  String get voiceUploading => 'Голосовое загружается';

  @override
  String get voiceDownloading => 'Голосовое скачивается';

  @override
  String get roleSupplier => 'Снабженец';

  @override
  String get roleAccountant => 'Бухгалтер';

  @override
  String get errorConflict => 'Заявка уже изменилась. Проверьте её ещё раз';

  @override
  String get teamEntryHint => 'Сотрудники и приглашения';

  @override
  String get navSupply => 'Снабжение';

  @override
  String get supplyTitle => 'Снабжение';

  @override
  String get supplyNew => 'Новая заявка';

  @override
  String get supplyOrder => 'Заказать материалы';

  @override
  String get supplyFilterMine => 'Ждут вас';

  @override
  String supplyFilterMineCount(int count) {
    return 'Ждут вас · $count';
  }

  @override
  String get supplyFilterOpen => 'Все в работе';

  @override
  String get supplyFilterClosed => 'Завершённые';

  @override
  String get supplyEmptyMine => 'От вас ничего не ждут';

  @override
  String get supplyEmptyOpen => 'Нет заявок в работе';

  @override
  String get supplyEmptyClosed => 'Завершённых заявок пока нет';

  @override
  String get supplyEmptyForemanHint =>
      'Нажмите «Новая заявка», чтобы заказать материалы на объект';

  @override
  String get supplyNotFound => 'Заявка не найдена';

  @override
  String get supplySumToApprove => 'Ждут утверждения';

  @override
  String get supplySumOnTheWay => 'Выдано, ещё не на объекте';

  @override
  String supplyNumber(int number) {
    return 'Заявка №$number';
  }

  @override
  String get supplyStatusRequested => 'Ждёт цен';

  @override
  String get supplyStatusPriced => 'Ждёт утверждения';

  @override
  String get supplyStatusApproved => 'Ждёт денег';

  @override
  String get supplyStatusFunded => 'Закупка';

  @override
  String get supplyStatusPurchased => 'В пути';

  @override
  String get supplyStatusPartial => 'Получена частично';

  @override
  String get supplyStatusReceived => 'Получена';

  @override
  String get supplyStatusRejected => 'Отклонена';

  @override
  String get supplyStatusCancelled => 'Отменена';

  @override
  String get supplyEventCreated => 'Заявка создана';

  @override
  String get supplyEventPriced => 'Цены поставлены';

  @override
  String get supplyEventApproved => 'Сумма утверждена';

  @override
  String get supplyEventReturned => 'Возвращена на пересчёт';

  @override
  String get supplyEventRejected => 'Заявка отклонена';

  @override
  String get supplyEventFunded => 'Деньги выданы';

  @override
  String get supplyEventPurchased => 'Материалы закуплены';

  @override
  String get supplyEventReceived => 'Доставка принята';

  @override
  String get supplyEventClosed => 'Закрыта без остатка';

  @override
  String get supplyEventCancelled => 'Заявка отменена';

  @override
  String supplyWaitingFor(String role) {
    return 'Ждём: $role';
  }

  @override
  String supplyStepOf(int step, int count) {
    return 'Шаг $step из $count';
  }

  @override
  String supplyAuthor(String name) {
    return 'Заказал(а): $name';
  }

  @override
  String supplyNeededBy(String date) {
    return 'Нужно к дате: $date';
  }

  @override
  String get supplyNeededByLabel => 'К какому дню нужно';

  @override
  String get supplyNeededByEmpty => 'Не указано';

  @override
  String get supplyMaterials => 'Материалы';

  @override
  String get supplyUnits => 'шт,мешок,кг,т,м,м²,м³,л,лист,рулон';

  @override
  String get supplyItemName => 'Материал';

  @override
  String get supplyItemNameHint => 'Цемент М400';

  @override
  String supplyItemQuantity(String unit) {
    return 'Количество, $unit';
  }

  @override
  String get supplyAddItem => 'Добавить материал';

  @override
  String get supplyInvalidNumber => 'Введите число больше нуля';

  @override
  String get supplyNote => 'Примечание';

  @override
  String get supplyNoteHint => 'Марка, размеры, куда привезти';

  @override
  String get supplySend => 'Отправить снабжению';

  @override
  String supplyCreated(int number) {
    return 'Заявка №$number отправлена';
  }

  @override
  String get supplyTotal => 'Итого';

  @override
  String get supplyItemSum => 'Сумма';

  @override
  String supplyPricePer(String unit) {
    return 'Цена за $unit, сом';
  }

  @override
  String get supplySendToApproval => 'Отправить на утверждение';

  @override
  String get supplyPricesSent => 'Цены отправлены на утверждение';

  @override
  String get supplyComment => 'Комментарий';

  @override
  String get supplyPriceCommentHint => 'Поставщик, условия, срок доставки';

  @override
  String get supplyReason => 'Причина';

  @override
  String get supplyReasonHint => 'Её увидят все участники заявки';

  @override
  String get supplyActionPrice => 'Поставить цены';

  @override
  String get supplyApprove => 'Утвердить';

  @override
  String supplyApproveTitle(String amount) {
    return 'Утвердить $amount?';
  }

  @override
  String get supplyApproveText =>
      'После этого бухгалтерия сможет выдать деньги снабжению.';

  @override
  String get supplyActionReturn => 'На пересчёт';

  @override
  String get supplyActionReject => 'Отклонить';

  @override
  String get supplyActionCancel => 'Отменить заявку';

  @override
  String get supplyCancelText =>
      'Снабжение больше не увидит эту заявку среди новых.';

  @override
  String get supplyActionFund => 'Выдать деньги';

  @override
  String supplyFundTitle(String amount) {
    return 'Выдать $amount';
  }

  @override
  String get supplyFundHint =>
      'Выберите, как вы передали деньги снабжению. Приложение только записывает выдачу, само оно ничего не переводит.';

  @override
  String get supplyPaymentCash => 'Наличными';

  @override
  String get supplyPaymentTransfer => 'Переводом на счёт';

  @override
  String get supplyPaymentLabel => 'Как выдано';

  @override
  String get supplyActionPurchase => 'Отметить закупку';

  @override
  String get supplyGiven => 'Выдано';

  @override
  String get supplySpentLabel => 'Потрачено, сом';

  @override
  String get supplySpent => 'Потрачено';

  @override
  String get supplyOverspent => 'Перерасход';

  @override
  String get supplySaved => 'Осталось';

  @override
  String get supplyReceiptPhotos => 'Фото чека';

  @override
  String get supplyPurchaseCommentHint => 'Где куплено, когда привезут';

  @override
  String get supplyPurchaseSubmit => 'Материалы закуплены';

  @override
  String get supplyPurchaseSaved => 'Закупка отмечена, ждём доставку';

  @override
  String get supplyActionReceive => 'Принять доставку';

  @override
  String get supplyReceiveHint =>
      'Укажите, сколько всего уже на объекте. Если привезли не всё, исправьте количество.';

  @override
  String supplyOrdered(String quantity) {
    return 'Заказано: $quantity';
  }

  @override
  String supplyReceivedLabel(String unit) {
    return 'Всего получено, $unit';
  }

  @override
  String supplyReceivedBefore(String quantity) {
    return 'Раньше уже принято $quantity';
  }

  @override
  String supplyArrived(String quantity) {
    return 'Получено: $quantity';
  }

  @override
  String get supplyNothingReceived => 'Укажите, что привезли';

  @override
  String get supplyDeliveryPhotos => 'Фото доставки';

  @override
  String get supplyReceiveCommentHint => 'Качество, чего не хватает';

  @override
  String get supplyReceiveSubmit => 'Всё получено';

  @override
  String get supplyReceiveSubmitPart => 'Получено частично';

  @override
  String get supplyReceivedAll => 'Доставка принята';

  @override
  String get supplyReceivedPart => 'Принято частично, заявка ждёт остаток';

  @override
  String get supplyActionClose => 'Закрыть без остатка';

  @override
  String get supplyHistory => 'История';

  @override
  String moneyAmount(String amount) {
    return '$amount сом';
  }
}
