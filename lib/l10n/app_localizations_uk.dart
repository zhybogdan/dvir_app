// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get appTitle => 'Двір';

  @override
  String get scopesTitle => 'Мої об’єкти';

  @override
  String scopePapers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count документа',
      many: '$count документів',
      few: '$count документи',
      one: '$count документ',
    );
    return '$_temp0';
  }

  @override
  String scopeFacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count факту',
      many: '$count фактів',
      few: '$count факти',
      one: '$count факт',
    );
    return '$_temp0';
  }

  @override
  String scopeInside(int count) {
    return '$count усередині';
  }

  @override
  String get scopesCommunities => 'Спільноти';

  @override
  String get scopesUnits => 'Оселі';

  @override
  String get scopePending => 'Очікує підтвердження';

  @override
  String get addScope => 'Додати';

  @override
  String get scopesEmptyLead =>
      'Почніть з того, що вам належить: дім, квартира, гараж чи ділянка.';

  @override
  String get scopesEmptyCreate => 'Створіть перший об’єкт';

  @override
  String get scopesEmptyCreateWhy =>
      'Далі до нього лягають документи, факти й телефони';

  @override
  String get scopesEmptyRestore => 'Відновіть з копії';

  @override
  String get scopesEmptyRestoreWhy =>
      'Якщо на старому телефоні вже все записано';

  @override
  String get memberStatusPending => 'Очікує підтвердження';

  @override
  String get memberStatusActive => 'Активний';

  @override
  String get memberStatusRejected => 'Відхилено';

  @override
  String get memberStatusBlocked => 'Доступ закрито';

  @override
  String get profileTitle => 'Профіль';

  @override
  String get navObjects => 'Об’єкти';

  @override
  String get profileHint =>
      'Ім’я побачать люди у ваших оселях — без нього ви для них просто «Мешканець».';

  @override
  String get profileName => 'Ім’я';

  @override
  String get profileNameHint => 'Марія Левченко';

  @override
  String get profileNameRequired => 'Введіть ім’я';

  @override
  String get profilePhone => 'Телефон';

  @override
  String get profilePhoneHint => '+380 67 123 45 67';

  @override
  String get profilePhoneInvalid => 'Схоже, це не номер';

  @override
  String get profileSaved => 'Збережено';

  @override
  String get settingsTitle => 'Налаштування';

  @override
  String aboutVersion(String version) {
    return 'Версія $version';
  }

  @override
  String get settingsStoredHere => 'Усе лежить на цьому телефоні';

  @override
  String get settingsTheme => 'Тема';

  @override
  String get settingsThemeLight => 'Світла';

  @override
  String get settingsThemeDark => 'Темна';

  @override
  String get settingsThemeSystem => 'Системна';

  @override
  String get settingsLanguage => 'Мова';

  @override
  String get settingsLanguageUk => 'Українська';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String settingsUnitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count об’єкта',
      many: '$count об’єктів',
      few: '$count об’єкти',
      one: '$count об’єкт',
    );
    return '$_temp0';
  }

  @override
  String settingsSizeKilobytes(String size) {
    return '$size КБ';
  }

  @override
  String settingsSizeMegabytes(String size) {
    return '$size МБ';
  }

  @override
  String get backupCreate => 'Створити копію';

  @override
  String get backupCreateHint =>
      'Усі записи, документи й контакти одним архівом. Копія, що лежить тільки на цьому телефоні, зникне разом із ним, тож краще надіслати її ще й у хмару або на комп’ютер.';

  @override
  String get backupDestinationTitle => 'Куди зберегти копію';

  @override
  String get backupDestinationDevice => 'На цей телефон';

  @override
  String get backupDestinationDeviceHint => 'У «Завантаження» або іншу папку';

  @override
  String get backupDestinationSend => 'Надіслати';

  @override
  String get backupDestinationSendHint => 'У хмару, месенджер чи на пошту';

  @override
  String get backupLastNever => 'Копії ще не робили';

  @override
  String get backupLastToday => 'Остання копія: сьогодні';

  @override
  String get backupLastYesterday => 'Остання копія: вчора';

  @override
  String backupLastDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count днів',
      few: '$count дні',
      one: '$count день',
    );
    return 'Остання копія: $_temp0 тому';
  }

  @override
  String get backupRestore => 'Відновити з копії';

  @override
  String get backupRestoreHint =>
      'Візьме архів і замінить ним усе, що зараз у застосунку.';

  @override
  String get backupRestoreConfirmTitle => 'Відновити з копії?';

  @override
  String backupRestoreConfirmBody(
    String date,
    int units,
    int documents,
    int contacts,
  ) {
    return 'Копія від $date.\nОб’єкти: $units\nДокументи: $documents\nКонтакти: $contacts\n\nУсе, що зараз у застосунку, буде замінено тим, що в копії.';
  }

  @override
  String get backupRestoreConfirmCta => 'Відновити';

  @override
  String get backupRestored => 'Відновлено з копії';

  @override
  String get signIn => 'Увійти';

  @override
  String get signUp => 'Зареєструватися';

  @override
  String get signOut => 'Вийти';

  @override
  String get email => 'Ел. пошта';

  @override
  String get password => 'Пароль';

  @override
  String get confirmPassword => 'Підтвердьте пароль';

  @override
  String get welcomeBack => 'З поверненням';

  @override
  String get createAccount => 'Створити акаунт';

  @override
  String get dontHaveAccount => 'Немає акаунту? Зареєструйтесь';

  @override
  String get alreadyHaveAccount => 'Вже маєте акаунт? Увійдіть';

  @override
  String get emailRequired => 'Введіть ел. пошту';

  @override
  String get invalidEmail => 'Перевірте адресу';

  @override
  String get passwordRequired => 'Введіть пароль';

  @override
  String get passwordTooShort => 'Щонайменше 6 символів';

  @override
  String get passwordsDontMatch => 'Паролі не збігаються';

  @override
  String get confirmEmailTitle => 'Перевірте пошту';

  @override
  String confirmEmailBody(String email) {
    return 'Ми надіслали лист на $email. Відкрийте посилання, щоб завершити реєстрацію.';
  }

  @override
  String get backToSignIn => 'Повернутися до входу';

  @override
  String get onboardingTitle => 'З чого почнемо?';

  @override
  String get onboardingCreateCommunity => 'Створити спільноту';

  @override
  String get onboardingCreateUnit => 'Створити оселю';

  @override
  String get onboardingJoinByCode => 'Приєднатися за кодом';

  @override
  String get pendingApprovalTitle => 'Заявку надіслано';

  @override
  String get pendingApprovalBody =>
      'Очікуйте підтвердження. Ми відкриємо доступ, щойно заявку розглянуть.';

  @override
  String get rejectedTitle => 'Заявку відхилено';

  @override
  String get rejectedBody =>
      'Ваш запит на приєднання відхилили. Спробуйте попросити код ще раз у того, хто вас запрошував.';

  @override
  String get blockedTitle => 'Доступ закрито';

  @override
  String get blockedBody => 'Господар оселі закрив вам доступ.';

  @override
  String get refreshCta => 'Оновити';

  @override
  String get withdraw => 'Відкликати';

  @override
  String get withdrawRequest => 'Відкликати заявку';

  @override
  String get withdrawRequestTitle => 'Відкликати заявку?';

  @override
  String get withdrawRequestBody =>
      'Ви зможете подати її знову за тим самим кодом.';

  @override
  String get pendingOtherWays => 'Створити свою оселю або ввести інший код';

  @override
  String get joinByCodeIntro =>
      'Введіть код запрошення, який вам надіслали, щоб приєднатися до спільноти або оселі.';

  @override
  String get joinCodeHint => 'A3F9C1B2';

  @override
  String get joinCodeRequired => 'Введіть код запрошення';

  @override
  String get joinCta => 'Приєднатися';

  @override
  String get communityName => 'Назва спільноти';

  @override
  String get communityNameHint => 'ОСББ «Каштан»';

  @override
  String get communityNameRequired => 'Введіть назву спільноти';

  @override
  String get communityType => 'Тип спільноти';

  @override
  String get communityAddress => 'Адреса';

  @override
  String get communityAddressHint => 'вул. Хрещатик, 1';

  @override
  String get communityCity => 'Місто';

  @override
  String get communityCityHint => 'Київ';

  @override
  String get optional => 'необов’язково';

  @override
  String fieldTooLong(int max) {
    return 'Максимум $max символів';
  }

  @override
  String get createCommunityCta => 'Створити спільноту';

  @override
  String get communityTypeOsbb => 'ОСББ';

  @override
  String get communityTypeResidentialComplex => 'Житловий комплекс';

  @override
  String get communityTypeDachaCooperative => 'Дачний кооператив';

  @override
  String get communityTypeGarageCooperative => 'Гаражний кооператив';

  @override
  String get communityTypeCottageTown => 'Котеджне містечко';

  @override
  String get communityTypeDormitory => 'Гуртожиток';

  @override
  String get communityTypeCustom => 'Інше';

  @override
  String get unitCreateTitle => 'Новий об’єкт';

  @override
  String get unitName => 'Назва';

  @override
  String get unitNameHint => 'Будинок 223';

  @override
  String get unitNameRequired => 'Введіть назву об’єкта';

  @override
  String get unitType => 'Тип';

  @override
  String unitTypeMore(String count) {
    return 'Ще $count…';
  }

  @override
  String get createUnitCta => 'Створити';

  @override
  String get unitTypeHouse => 'Будинок';

  @override
  String get unitTypeApartment => 'Квартира';

  @override
  String get unitTypeRoom => 'Кімната';

  @override
  String get unitTypeGarage => 'Гараж';

  @override
  String get unitTypePlot => 'Ділянка';

  @override
  String get unitTypeBasement => 'Підвал';

  @override
  String get unitTypeSummerKitchen => 'Літня кухня';

  @override
  String get unitTypeSummerHouse => 'Літній будинок';

  @override
  String get unitTypeShed => 'Сарай';

  @override
  String get unitTypePool => 'Басейн';

  @override
  String get unitTypeBalcony => 'Балкон';

  @override
  String get unitTypeLoggia => 'Лоджія';

  @override
  String get unitTypeBathroom => 'Санвузол';

  @override
  String get unitTypeCorridor => 'Коридор';

  @override
  String get unitTypeStoreroom => 'Комора';

  @override
  String get unitTypeOffice => 'Офіс';

  @override
  String get unitTypeCustom => 'Інше';

  @override
  String get unitTypeGroupMain => 'Стоїть за адресою';

  @override
  String get unitTypeGroupRooms => 'Усередині';

  @override
  String get unitTypeGroupBuildings => 'Окремі споруди';

  @override
  String get unitTypeGroupOther => 'Різне';

  @override
  String get unitRoleOwner => 'Власник';

  @override
  String get unitRoleFamily => 'Родина';

  @override
  String get unitRoleTenant => 'Орендар';

  @override
  String get unitPeople => 'Мешканці';

  @override
  String get unitPeopleEmpty =>
      'Родина, орендар, хтось із ключами. Ті, кому ця оселя теж потрібна.';

  @override
  String get giveAccess => 'Дати доступ';

  @override
  String get unnamedMember => 'Мешканець';

  @override
  String unnamedMemberNumbered(int number) {
    return 'Мешканець $number';
  }

  @override
  String get cancel => 'Скасувати';

  @override
  String get moreActions => 'Ще';

  @override
  String get approve => 'Підтвердити';

  @override
  String get reject => 'Відхилити';

  @override
  String get changeRole => 'Змінити роль';

  @override
  String get removeMember => 'Видалити';

  @override
  String get rejectTitle => 'Відхилити заявку?';

  @override
  String rejectBody(String name) {
    return '$name не отримає доступу до цієї оселі. Заявку можна буде подати ще раз.';
  }

  @override
  String get removeMemberTitle => 'Видалити мешканця?';

  @override
  String removeMemberBody(String name) {
    return '$name втратить доступ до цієї оселі та всього, що до неї належить.';
  }

  @override
  String get roleSheetTitle => 'Роль в оселі';

  @override
  String get rotateCode => 'Оновити код';

  @override
  String get codeRotated => 'Код оновлено';

  @override
  String get rotateCodeTitle => 'Оновити код?';

  @override
  String get rotateCodeBody =>
      'Старий код перестане працювати. Тим, кого ще не додали, доведеться надіслати новий.';

  @override
  String get unitAddNotAllowed => 'Сюди не можна нічого додати';

  @override
  String get deleteUnit => 'Видалити';

  @override
  String deleteUnitTitle(String label) {
    return 'Видалити «$label»?';
  }

  @override
  String get deleteUnitBody =>
      'Зникне все, що всередині, і всі мешканці. Дію не можна скасувати.';

  @override
  String get deleteUnitBodyOnDevice =>
      'Зникне все, що всередині. Дію не можна скасувати.';

  @override
  String get unitAttributes => 'Що варто знати';

  @override
  String get unitAttributesAll => 'Усі';

  @override
  String get unitAttributesEmpty =>
      'Поверховість, рік побудови, матеріал стін. Запишіть те, що варто пам’ятати про цей об’єкт.';

  @override
  String get unitAttributeAdd => 'Додати факт';

  @override
  String get unitAttributeAddTitle => 'Новий факт';

  @override
  String get unitAttributeEditTitle => 'Факт';

  @override
  String get unitAttributeName => 'Назва';

  @override
  String get unitAttributeNameHint => 'Номер лічильника';

  @override
  String get unitFactYearBuilt => 'Рік побудови';

  @override
  String get unitFactArea => 'Площа';

  @override
  String get unitFactFloors => 'Поверховість';

  @override
  String get unitFactWalls => 'Матеріал стін';

  @override
  String get unitFactHeating => 'Опалення';

  @override
  String get unitAttributeNameRequired => 'Вкажіть назву';

  @override
  String get unitAttributeValue => 'Значення';

  @override
  String get unitAttributeValueHint => '09143281';

  @override
  String get unitAttributeValueRequired => 'Вкажіть значення';

  @override
  String get editAttribute => 'Редагувати';

  @override
  String get deleteAttribute => 'Видалити';

  @override
  String get deleteAttributeTitle => 'Видалити характеристику?';

  @override
  String deleteAttributeBody(String name) {
    return '«$name» зникне з опису цього об’єкта.';
  }

  @override
  String get documents => 'Документи';

  @override
  String get allDocumentsEmpty =>
      'Тут зберуться документи з усіх ваших об’єктів.';

  @override
  String get documentsEmpty =>
      'Техпаспорт, договори, гарантії. Тут зберігаються документи, які підтверджують те, що записано вище.';

  @override
  String documentsShowAll(int count) {
    return 'Показати всі $count';
  }

  @override
  String get documentSourceTitle => 'Додати документ';

  @override
  String get documentSourceCamera => 'Сфотографувати';

  @override
  String get documentSourceCameraHint => 'Документ переді мною';

  @override
  String get documentSourceGallery => 'З галереї';

  @override
  String get documentSourceGalleryHint => 'Вже сфотографовано';

  @override
  String get documentSourceFile => 'Файл';

  @override
  String get documentSourceFileHint => 'PDF на телефоні';

  @override
  String get documentAddTitle => 'Новий документ';

  @override
  String get documentEditTitle => 'Назва документа';

  @override
  String get documentName => 'Назва';

  @override
  String get documentNameHint => 'Техпаспорт';

  @override
  String get documentNameRequired => 'Вкажіть назву';

  @override
  String documentSizeKb(String size) {
    return '$size КБ';
  }

  @override
  String documentSizeMb(String size) {
    return '$size МБ';
  }

  @override
  String documentAddedOn(String date) {
    return 'Додано $date';
  }

  @override
  String documentPhotoTitle(String date) {
    return 'Фото $date';
  }

  @override
  String documentMonth(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'Січень',
      '2': 'Лютий',
      '3': 'Березень',
      '4': 'Квітень',
      '5': 'Травень',
      '6': 'Червень',
      '7': 'Липень',
      '8': 'Серпень',
      '9': 'Вересень',
      '10': 'Жовтень',
      '11': 'Листопад',
      '12': 'Грудень',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String documentMonthOfYear(String month, String year) {
    return '$month $year';
  }

  @override
  String get shareDocument => 'Поділитися';

  @override
  String get editDocument => 'Перейменувати';

  @override
  String get deleteDocument => 'Видалити';

  @override
  String get deleteDocumentTitle => 'Видалити документ?';

  @override
  String deleteDocumentBody(String title) {
    return '«$title» зникне разом із файлом. Дію не можна скасувати.';
  }

  @override
  String get contacts => 'Кому дзвонити';

  @override
  String get allContactsEmpty => 'Тут зберуться номери з усіх ваших об’єктів.';

  @override
  String get objectPickerTitle => 'До якого об’єкта';

  @override
  String get contactsEmpty =>
      'Свій електрик, сантехнік, аварійна газу. Номери, які шукають, коли вже нема часу шукати.';

  @override
  String contactsShowAll(int count) {
    return 'Показати всі $count';
  }

  @override
  String get contactAddTitle => 'Новий контакт';

  @override
  String get contactEditTitle => 'Контакт';

  @override
  String get contactName => 'Ім’я';

  @override
  String get contactNameHint => 'Сергій';

  @override
  String get contactNameRequired => 'Вкажіть ім’я';

  @override
  String get contactRole => 'Хто це';

  @override
  String get contactRoleHint => 'Електрик';

  @override
  String get contactPhone => 'Телефон';

  @override
  String get contactPhoneHint => '+38 067 123 45 67';

  @override
  String get contactPhoneRequired => 'Вкажіть номер';

  @override
  String get contactPhoneInvalid => 'Схоже, це не номер';

  @override
  String get contactCallFailed => 'Не вдалося відкрити набір номера';

  @override
  String get copyPhone => 'Скопіювати номер';

  @override
  String get phoneCopied => 'Номер скопійовано';

  @override
  String get shareContact => 'Поділитися';

  @override
  String shareContactText(String name, String phone) {
    return '$name: $phone';
  }

  @override
  String shareContactTextWithRole(String name, String role, String phone) {
    return '$name, $role: $phone';
  }

  @override
  String get editContact => 'Змінити';

  @override
  String get deleteContact => 'Видалити';

  @override
  String get deleteContactTitle => 'Видалити контакт?';

  @override
  String deleteContactBody(String name) {
    return '«$name» зникне зі списку цього об’єкта.';
  }

  @override
  String get unitNested => 'Усередині';

  @override
  String get unitNestedEmpty =>
      'Кімната, гараж, літня кухня, ділянка. Додайте те, що ведете окремо.';

  @override
  String get unitStartLead =>
      'Усе одразу записувати не треба. Почніть з того, що доведеться шукати першим.';

  @override
  String unitStartFacts(String type) {
    return 'Запишіть, що це за $type';
  }

  @override
  String get unitStartFactsWhy => 'Те, що варто пам’ятати';

  @override
  String get unitStartDocument => 'Додайте техпаспорт';

  @override
  String get unitStartDocumentNested => 'Додайте документ';

  @override
  String get unitStartDocumentWhy =>
      'Документ, який підтверджує те, що записано вище';

  @override
  String get unitStartContact => 'Додайте телефон';

  @override
  String get unitStartContactWhy =>
      'Номер, який шукають, коли вже нема часу шукати';

  @override
  String get unitStartAlso => 'Також:';

  @override
  String get unitStartAlsoNested => 'об’єкт усередині';

  @override
  String get unitStartAlsoReminder => 'нагадування';

  @override
  String get unitAddTitle => 'Новий об’єкт';

  @override
  String get unitAddCta => 'Додати';

  @override
  String get unitHeroAddDocument => 'Документ';

  @override
  String get unitHeroAddFact => 'Факт';

  @override
  String get unitEditTitle => 'Редагувати';

  @override
  String get saveCta => 'Зберегти';

  @override
  String unitHeadInside(String type, String parent) {
    return '$type · усередині: $parent';
  }

  @override
  String scopeNested(String items) {
    return 'Усередині: $items';
  }

  @override
  String scopeNestedMore(int count) {
    return '+$count';
  }

  @override
  String get communityCreatedTitle => 'Спільноту створено';

  @override
  String get unitCreatedTitle => 'Оселю створено';

  @override
  String get inviteCodeLabel => 'Код запрошення';

  @override
  String get inviteCodeHint =>
      'Поділіться цим кодом із мешканцями — за ним вони приєднаються до спільноти.';

  @override
  String get unitInviteCodeHint =>
      'Поділіться цим кодом із рідними — за ним вони приєднаються до оселі.';

  @override
  String get shareCode => 'Поділитися';

  @override
  String shareInviteText(String name, String code) {
    return 'Приєднуйтесь до «$name» у застосунку Двір. Код запрошення: $code';
  }

  @override
  String get copyCode => 'Скопіювати код';

  @override
  String get codeCopied => 'Код скопійовано';

  @override
  String get goToHome => 'На головну';

  @override
  String get errorNetwork => 'Немає з’єднання з інтернетом';

  @override
  String get errorServer => 'Помилка сервера. Спробуйте пізніше';

  @override
  String get errorNotFound => 'Не знайдено';

  @override
  String get errorUnknown => 'Неочікувана помилка';

  @override
  String get errorInvalidCredentials => 'Неправильна пошта або пароль';

  @override
  String get errorEmailAlreadyRegistered => 'Ця пошта вже зареєстрована';

  @override
  String get errorEmailAddressInvalid => 'Вкажіть справжню адресу пошти';

  @override
  String get errorSignUpDisabled => 'Реєстрацію тимчасово вимкнено';

  @override
  String get errorWeakPassword => 'Пароль надто простий';

  @override
  String get errorEmailNotConfirmed => 'Спочатку підтвердьте пошту';

  @override
  String get errorTooManyRequests => 'Забагато спроб. Спробуйте пізніше';

  @override
  String get errorAuthUnknown => 'Не вдалося виконати дію';

  @override
  String get errorInvalidInviteCode =>
      'Такого коду не існує. Перевірте його ще раз';

  @override
  String get errorNotAllowed => 'Недостатньо прав для цієї дії';

  @override
  String get errorNotAuthenticated => 'Сеанс завершився. Увійдіть ще раз';

  @override
  String get errorLastAdmin =>
      'Це остання людина, яка керує. Спочатку призначте когось іншого';

  @override
  String get errorSelfModeration => 'Не можна змінити власний статус';

  @override
  String get errorScopeUnknown => 'Не вдалося виконати дію';

  @override
  String get errorFileTooLarge => 'Файл завеликий. Максимум 20 МБ';

  @override
  String get errorFileTypeNotAllowed => 'Такий тип файлу не підтримується';

  @override
  String get errorFileMissing => 'Файл не знайдено. Можливо, його вже видалили';

  @override
  String get errorFileUnknown => 'Не вдалося обробити файл';

  @override
  String get errorFileCannotOpen => 'Немає застосунку, який відкриє цей файл';

  @override
  String get errorNotABackup => 'Це не схоже на резервну копію';

  @override
  String get errorBackupFromNewerApp =>
      'Копію зробила новіша версія застосунку. Спочатку оновіть його';

  @override
  String get errorBackupCannotWrite =>
      'Не вдалося створити копію. Можливо, на пристрої немає місця';

  @override
  String get errorBackupCannotRead => 'Не вдалося прочитати цей файл';

  @override
  String get errorRestoreFailed =>
      'Не вдалося відновити з копії. Дані не змінено';

  @override
  String get errorRestoreFilesIncomplete =>
      'Записи відновлено, але не всі файли. Спробуйте відновити з тієї самої копії ще раз';

  @override
  String get errorBackupUnknown => 'Не вдалося виконати дію з резервною копією';

  @override
  String get reminders => 'Нагадування';

  @override
  String get remindersEmpty =>
      'Страховка, повірка лічильників, обслуговування котла. Дати, які легко пропустити.';

  @override
  String remindersShowAll(int count) {
    return 'Показати всі $count';
  }

  @override
  String remindersAllLink(int count) {
    return 'Усі нагадування: $count';
  }

  @override
  String get remindersDone => 'Виконані';

  @override
  String reminderDoneOn(String date) {
    return 'Виконано $date';
  }

  @override
  String get reminderToday => 'Сьогодні';

  @override
  String reminderInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Через $count дня',
      many: 'Через $count днів',
      few: 'Через $count дні',
      one: 'Через $count день',
    );
    return '$_temp0';
  }

  @override
  String reminderOverdueDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Прострочено на $count дня',
      many: 'Прострочено на $count днів',
      few: 'Прострочено на $count дні',
      one: 'Прострочено на $count день',
    );
    return '$_temp0';
  }

  @override
  String reminderNoticeBody(String when, String object) {
    return '$when · $object';
  }

  @override
  String get reminderComplete => 'Виконано';

  @override
  String reminderNextOn(String date) {
    return 'Наступного разу $date';
  }

  @override
  String get reminderSkip => 'Пропустити раз';

  @override
  String get reminderPostpone => 'Відкласти';

  @override
  String get reminderPostponeWeek => 'На тиждень';

  @override
  String get reminderPostponeMonth => 'На місяць';

  @override
  String get reminderPostponePick => 'Обрати дату';

  @override
  String reminderMovedTo(String date) {
    return 'Перенесено на $date';
  }

  @override
  String get reminderUndo => 'Скасувати';

  @override
  String get reminderReopen => 'Повернути';

  @override
  String get reminderHistory => 'Історія';

  @override
  String get reminderHistoryEmpty =>
      'Тут з’являться дні, коли нагадування виконали або пропустили.';

  @override
  String get reminderLogSkipped => 'Пропущено';

  @override
  String get reminderNoteAdd => 'Додати нотатку';

  @override
  String get reminderNoteTitle => 'Нотатка';

  @override
  String get reminderNoteHint => 'Що зробили, хто, скільки коштувало';

  @override
  String get reminderPause => 'Призупинити';

  @override
  String get reminderResume => 'Відновити';

  @override
  String get reminderPaused => 'На паузі';

  @override
  String get reminderOpenObject => 'Відкрити об’єкт';

  @override
  String get remindAboutDocument => 'Нагадати про термін';

  @override
  String get reminderOpenDocument => 'Відкрити документ';

  @override
  String reminderSetOn(String date) {
    return 'Нагадування на $date збережено';
  }

  @override
  String dueOverdueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count прострочених',
      many: '$count прострочених',
      few: '$count прострочені',
      one: '$count прострочене',
    );
    return '$_temp0';
  }

  @override
  String dueSoonCount(int count) {
    return '$count скоро';
  }

  @override
  String get remindersOverdue => 'Прострочено';

  @override
  String get remindersSoon => 'Скоро';

  @override
  String get remindersLater => 'Пізніше';

  @override
  String get remindersAheadEmpty =>
      'Попереду жодної дати. Нагадування додають на сторінці об’єкта.';

  @override
  String reminderLastDone(String date) {
    return 'Востаннє $date';
  }

  @override
  String get editReminder => 'Змінити';

  @override
  String get deleteReminder => 'Видалити';

  @override
  String get deleteReminderTitle => 'Видалити нагадування?';

  @override
  String deleteReminderBody(String title) {
    return '«$title» зникне з нагадувань цього об’єкта.';
  }

  @override
  String get reminderAddTitle => 'Нове нагадування';

  @override
  String get reminderEditTitle => 'Нагадування';

  @override
  String get reminderTitle => 'Про що нагадати';

  @override
  String get reminderTitleHint => 'Страховка будинку';

  @override
  String get reminderTitleRequired => 'Вкажіть, про що нагадати';

  @override
  String get reminderDate => 'Коли';

  @override
  String get reminderDateHint => 'Оберіть день';

  @override
  String get reminderDateRequired => 'Вкажіть день';

  @override
  String get reminderRepeat => 'Повторювати';

  @override
  String get reminderRepeatNone => 'Не повторювати';

  @override
  String get reminderRepeatMonthly => 'Щомісяця';

  @override
  String get reminderRepeatYearly => 'Щороку';

  @override
  String reminderRepeatMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Кожні $count місяця',
      many: 'Кожні $count місяців',
      few: 'Кожні $count місяці',
      one: 'Кожен $count місяць',
    );
    return '$_temp0';
  }

  @override
  String reminderRepeatYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Кожні $count року',
      many: 'Кожні $count років',
      few: 'Кожні $count роки',
      one: 'Кожен $count рік',
    );
    return '$_temp0';
  }

  @override
  String get reminderLead => 'Нагадати за';

  @override
  String get reminderLeadWeek => 'Тиждень';

  @override
  String get reminderLeadMonth => 'Місяць';

  @override
  String get reminderLeadQuarter => '3 місяці';

  @override
  String get errorTitle => 'Щось пішло не так';

  @override
  String get retry => 'Повторити';
}
