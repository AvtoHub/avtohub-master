// Простая локализация без генерации кода
class AppStrings {
  AppStrings._();

  // ── Общие ──────────────────────────────────────────────
  static const String appName = 'AvtoHub Мастер';
  static const String ok = 'OK';
  static const String cancel = 'Отмена';
  static const String save = 'Сохранить';
  static const String close = 'Закрыть';
  static const String loading = 'Загрузка...';
  static const String error = 'Ошибка';
  static const String success = 'Успешно';
  static const String retry = 'Повторить';
  static const String confirm = 'Подтвердить';
  static const String edit = 'Редактировать';
  static const String delete = 'Удалить';
  static const String back = 'Назад';
  static const String next = 'Далее';
  static const String skip = 'Пропустить';
  static const String done = 'Готово';
  static const String yes = 'Да';
  static const String no = 'Нет';
  static const String required = 'Обязательное поле';

  // ── Аутентификация ─────────────────────────────────────
  static const String signIn = 'Войти';
  static const String signUp = 'Зарегистрироваться';
  static const String signOut = 'Выйти';
  static const String email = 'Email';
  static const String password = 'Пароль';
  static const String confirmPassword = 'Подтвердите пароль';
  static const String forgotPassword = 'Забыли пароль?';
  static const String signInWithGoogle = 'Войти через Google';
  static const String noAccount = 'Нет аккаунта?';
  static const String haveAccount = 'Уже есть аккаунт?';
  static const String emailRequired = 'Введите email';
  static const String passwordRequired = 'Введите пароль';
  static const String passwordTooShort = 'Минимум 6 символов';
  static const String passwordsNotMatch = 'Пароли не совпадают';
  static const String invalidEmail = 'Неверный формат email';
  static const String resetPassword = 'Сбросить пароль';
  static const String resetPasswordSent =
      'Письмо для сброса пароля отправлено';

  // ── Онбординг ──────────────────────────────────────────
  static const String onboardingTitle = 'Стань мастером AvtoHub';
  static const String onboardingSubtitle =
      'Заполните профиль, чтобы начать принимать заявки';
  static const String personalInfo = 'Личные данные';
  static const String fullName = 'Полное имя';
  static const String phoneNumber = 'Номер телефона';
  static const String profilePhoto = 'Фото профиля';
  static const String selectPhoto = 'Выбрать фото';
  static const String serviceTypes = 'Типы услуг';
  static const String selectServices =
      'Выберите услуги, которые вы оказываете';
  static const String vehicleInfo = 'Данные транспорта';
  static const String vehicleMake = 'Марка';
  static const String vehicleModel = 'Модель';
  static const String vehicleYear = 'Год выпуска';
  static const String vehiclePlate = 'Гос. номер';
  static const String documents = 'Документы';
  static const String uploadDocuments =
      'Загрузите фото документов (тех. паспорт, права, страховка)';
  static const String uploadDocument = 'Загрузить документ';
  static const String awaitingVerification = 'Ожидание верификации';
  static const String awaitingVerificationDesc =
      'Ваши данные переданы на проверку администратору. '
      'После верификации вы сможете принимать заявки.';

  // ── Сервисы ────────────────────────────────────────────
  static const String towTruck = 'Эвакуатор';
  static const String tireChange = 'Шиномонтаж';
  static const String batteryCharge = 'Зарядка АКБ';
  static const String fuelDelivery = 'Доставка топлива';
  static const String emergencyRepair = 'Выездной ремонт';

  // ── Dashboard ─────────────────────────────────────────
  static const String dashboard = 'Главная';
  static const String online = 'Онлайн';
  static const String offline = 'Оффлайн';
  static const String goOnline = 'Перейти в онлайн';
  static const String goOffline = 'Перейти в оффлайн';
  static const String todayEarnings = 'Сегодня';
  static const String monthEarnings = 'За месяц';
  static const String completedJobs = 'Выполнено';
  static const String rating = 'Рейтинг';
  static const String activeJob = 'Активная заявка';
  static const String recentJobs = 'Последние заявки';
  static const String noRecentJobs = 'Нет завершённых заявок';
  static const String notVerified = 'Аккаунт не верифицирован';
  static const String notVerifiedDesc =
      'Дождитесь проверки документов администратором';

  // ── Заявки ────────────────────────────────────────────
  static const String newRequest = 'Новая заявка';
  static const String incomingRequests = 'Входящие заявки';
  static const String youOffline = 'Вы не в сети';
  static const String goOnlinePrompt =
      'Перейдите в режим "Онлайн" на главном экране, чтобы получать заявки';
  static const String newRequestsNearby =
      'Новые заявки в вашем районе появятся здесь';
  static const String openRequest = 'Открыть';
  static const String noIncomingRequests = 'Нет входящих заявок';
  static const String accept = 'Принять';
  static const String decline = 'Отклонить';
  static const String requestAccepted = 'Заявка принята';
  static const String requestDeclined = 'Заявка отклонена';
  static const String distanceToClient = 'До клиента';
  static const String estimatedArrival = 'Примерное время';
  static const String price = 'Стоимость';
  static const String enterPrice = 'Введите стоимость';
  static const String message = 'Сообщение';
  static const String sendOffer = 'Отправить предложение';
  static const String offerSent = 'Предложение отправлено';
  static const String waitingClientAcceptance =
      'Ждём подтверждения от клиента...';
  static const String clientAccepted = 'Клиент принял предложение!';
  static const String autoDeclined = 'Время вышло, заявка отклонена';

  // ── Активная заявка ────────────────────────────────────
  static const String activeJobTitle = 'Активная заявка';
  static const String departed = 'Выехал';
  static const String arrived = 'Прибыл';
  static const String startedWork = 'Начал работу';
  static const String completed = 'Завершил';
  static const String callClient = 'Позвонить';
  static const String cancelJob = 'Отменить';
  static const String cancelReason = 'Причина отмены';
  static const String cancelWarning =
      'Отмена заявки может повлиять на ваш рейтинг';
  static const String jobCompleted = 'Заявка завершена!';
  static const String updateStatus = 'Обновить статус';

  // ── Статусы ────────────────────────────────────────────
  static const String statusSearching = 'Поиск мастера';
  static const String statusAccepted = 'Принято';
  static const String statusDispatched = 'Мастер едет';
  static const String statusEnRoute = 'В пути';
  static const String statusArrived = 'Прибыл';
  static const String statusInProgress = 'Выполняется';
  static const String statusCompleted = 'Завершено';
  static const String statusCancelled = 'Отменено';

  // ── История ────────────────────────────────────────────
  static const String history = 'История';
  static const String noHistory = 'История пуста';
  static const String filter = 'Фильтр';
  static const String allStatuses = 'Все статусы';
  static const String allServices = 'Все услуги';
  static const String earned = 'Заработано';
  static const String clientReview = 'Отзыв клиента';
  static const String noReview = 'Нет отзыва';

  // ── Профиль ────────────────────────────────────────────
  static const String profile = 'Профиль';
  static const String editProfile = 'Редактировать профиль';
  static const String workSchedule = 'График работы';
  static const String workRadius = 'Зона работы';
  static const String paymentInfo = 'Платёжные данные';
  static const String bankCard = 'Карта банка';
  static const String bankPhone = 'Телефон (Click/Payme)';
  static const String description = 'О себе';
  static const String descriptionHint = 'Расскажите о своём опыте...';

  // ── Заработок ─────────────────────────────────────────
  static const String earnings = 'Заработок';
  static const String balance = 'Баланс';
  static const String pendingBalance = 'К выплате';
  static const String totalEarnings = 'Всего заработано';
  static const String transactions = 'История транзакций';
  static const String commission = 'Комиссия платформы';
  static const String noTransactions = 'Нет транзакций';

  // ── Чат ───────────────────────────────────────────────
  static const String chat = 'Чат';
  static const String typeMessage = 'Написать сообщение...';
  static const String send = 'Отправить';
  static const String noMessages = 'Нет сообщений';

  // ── Уведомления ───────────────────────────────────────
  static const String notifications = 'Уведомления';
  static const String noNotifications = 'Нет уведомлений';
  static const String markAllRead = 'Прочитать все';

  // ── Поддержка ─────────────────────────────────────────
  static const String support = 'Поддержка';
  static const String faq = 'FAQ';
  static const String rules = 'Правила работы';
  static const String contactSupport = 'Связаться с поддержкой';

  // ── Онбординг (доп.) ──────────────────────────────────
  static const String submitOnboarding = 'Отправить на проверку';
  static const String onboardingStep = 'Шаг'; // "Шаг 1 из 4"
  static const String onboardingOf = 'из';
  static const String workVehicleData = 'Данные вашего рабочего транспорта';
  static const String documentsRequired =
      'Загрузите: технический паспорт, водительские права и страховка';

  // ── Dashboard (доп.) ──────────────────────────────────
  static const String onlineReceivingRequests = 'Вы получаете новые заявки';
  static const String offlineGoOnline = 'Включите, чтобы получать заявки';
  static const String statisticsTitle = 'Статистика';
  static const String allLabel = 'Все';

  // ── Ошибки ────────────────────────────────────────────
  static const String networkError = 'Ошибка сети. Проверьте подключение.';
  static const String locationError = 'Не удалось получить геолокацию';
  static const String permissionDenied = 'Нет разрешения на геолокацию';
  static const String unknownError = 'Что-то пошло не так. Попробуйте ещё раз.';
  static const String errorSendingMessage = 'Не удалось отправить сообщение';
  static const String errorToggleOnline = 'Не удалось изменить статус';
  static const String errorLoadingData = 'Не удалось загрузить данные';
}
