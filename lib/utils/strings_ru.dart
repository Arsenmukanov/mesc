/// Русские строки интерфейса (единая точка для всего приложения).
abstract final class Ru {
  static const appTitle = 'MESC AI Подготовка';

  static String greeting(String? email) {
    final name = (email ?? '').split('@').first.trim();
    if (name.isEmpty) return appTitle;
    return 'Привет, $name';
  }

  static String streakDays(int n) {
    final mod10 = n % 10;
    final mod100 = n % 100;
    if (mod100 >= 11 && mod100 <= 14) return '🔥 $n дней';
    if (mod10 == 1) return '🔥 $n день';
    if (mod10 >= 2 && mod10 <= 4) return '🔥 $n дня';
    return '🔥 $n дней';
  }

  static const navHome = 'Главная';
  static const navSubjects = 'Предметы';
  static const navAi = 'ИИ';
  static const navProgress = 'Прогресс';
  static const navSettings = 'Настройки';

  static const sectionExam = 'До экзамена';
  static const sectionProgress = 'Обзор прогресса';
  static const sectionAi = 'Рекомендации ИИ';
  static const sectionContinue = 'Продолжить обучение';
  static const sectionWeak = 'Слабые темы';

  static const examCardTitle = 'Обратный отсчёт';

  static String examDaysLeft(int d) {
    if (d < 0) return 'Период экзаменов — без паники';
    if (d == 0) return 'Сегодня экзамен';
    if (d == 1) return 'Остался 1 день';
    return 'Осталось $d ${_dayWord(d)}';
  }

  static String _dayWord(int d) {
    final mod10 = d % 10;
    final mod100 = d % 100;
    if (mod100 >= 11 && mod100 <= 14) return 'дней';
    if (mod10 == 1) return 'день';
    if (mod10 >= 2 && mod10 <= 4) return 'дня';
    return 'дней';
  }

  static String mescDateLine(int month, int day) {
    const months = [
      '',
      'янв.',
      'февр.',
      'мар.',
      'апр.',
      'мая',
      'июн.',
      'июл.',
      'авг.',
      'сен.',
      'окт.',
      'нояб.',
      'дек.',
    ];
    return 'МЭСК · $day ${months[month]}';
  }

  static const progressInnerTitle = 'Ваша активность';
  static const completedLabel = 'Сделано';
  static const weakCountLabel = 'Слабые темы';
  static const weakLoading = '…';

  static const aiBlockTitle = 'Задачи на сегодня';
  static const aiBlockSubtitle = 'Персональные подсказки';

  static String aiTipWeak(int n) {
    final mod10 = n % 10;
    final mod100 = n % 100;
    String themes;
    if (mod100 >= 11 && mod100 <= 14) {
      themes = '$n тем';
    } else if (mod10 == 1) {
      themes = '$n тему';
    } else if (mod10 >= 2 && mod10 <= 4) {
      themes = '$n темы';
    } else {
      themes = '$n тем';
    }
    return 'Повторите $themes — интервальное повторение работает.';
  }

  static const aiTipNoWeak =
      'Зафиксируйте ошибки в «Проверке» — слабые темы появятся сами.';
  static String aiTipPriority(String subject) => 'Фокус дня: $subject — короткими блоками эффективнее.';
  static const aiTipLoop =
      'Сделайте одну проверку и один блок практики — замкните цикл.';

  static const btnCheck = 'Проверка';
  static const btnPractice = 'Практика';
  static const btnTheory = 'Теория';

  static const continueTitle = 'Продолжить обучение';
  static const continueSubtitle = 'С того места, где остановились';
  static const resume = 'Дальше';

  static const weakEmpty =
      'Пока нет слабых тем — запустите проверку или практику.';

  static const subjectsTitle = 'Предметы';
  static const subjectsHint =
      'Ваш профиль и языки с историей — без лишних карточек.';

  static const settingsTitle = 'Настройки';
  static const settingsFocusSection = 'Профиль';
  static const settingsFocusTileTitle = 'Основной предмет';
  static const settingsAppearance = 'Оформление';
  static const settingsAccount = 'Аккаунт';
  static const themeSystem = 'Система';
  static const themeLight = 'Светлая';
  static const themeDark = 'Тёмная';
  static const signOut = 'Выйти';
  static const signedIn = 'Вы вошли';

  static const loginSubtitle = 'Войдите, чтобы продолжить';
  static const email = 'Почта';
  static const password = 'Пароль';
  static const signIn = 'Войти';
  static const createAccount = 'Создать аккаунт';
  static const emailInvalid = 'Укажите корректную почту';
  static const passwordShort = 'Не меньше 6 символов';

  static const registerTitle = 'Регистрация';
  static const registerSubmit = 'Создать аккаунт';

  static const onboardingChoose = 'Выберите профиль';
  static const onboardingEmbeddedTitle = 'Изменить профиль';
  static const onboardingFooter =
      'Позже это можно сменить в настройках.';

  static const progressScreenTitle = 'Прогресс';
  static const momentumTitle = 'Общий темп';
  static String checksSummary(int total, int subjectCount) =>
      '$total проверок по $subjectCount предметам в приложении.';

  static const tabCheck = 'Проверка';
  static const tabPractice = 'Практика';
  static const tabTheory = 'Теория';

  static const aiAssistantTitle = 'Ассистент ИИ';
  static String aiAssistantFocus(String subject) => 'Фокус: $subject';

  static const aiQuickPrompts = 'Быстрые запросы';
  static const aiJumpTools = 'К инструментам';
  static const aiCheckWork = 'Проверка работы';

  static const aiPrompt1 = 'Краткий план повторения на 10 минут.';
  static const aiPrompt2 = 'Типичные ошибки перед МЭСК?';
  static const aiPrompt3 = 'Одна ключевая тема на эту неделю.';

  static const generating = 'Генерируем…';
  static const cached = 'Из кэша';
  static const working = 'Обрабатываем…';

  static const checkIntro =
      'Добавьте фото или введите ответ. OCR на устройстве (лучше латиница). '
      'Тот же текст даст кэшированный ответ ИИ.';
  static const gallery = 'Галерея';
  static const camera = 'Камера';
  static const analyze = 'Разбор';
  static const answerHint = 'Ваш ответ…';
  static const scoreTitle = 'Оценка';
  static const mistakesTitle = 'Замечания';
  static const improvedTitle = 'Улучшенный ответ';
  static const cachedBadge = 'Кэш';

  static const ocrDone = 'OCR готов — проверьте текст перед разбором.';
  static String ocrFail(Object e) => 'OCR не удался: $e';
  static String pickFail(Object e) => 'Не удалось выбрать фото: $e';
  static const needText = 'Сначала добавьте текст или фото.';
  static const analyzing = 'Разбираем ответ…';
  static const feedbackSaved = 'Разбор сохранён — ошибки добавлены в практику.';
  static const feedbackCached = 'Загружен кэшированный разбор.';
  static String analysisFail(Object e) => 'Разбор не выполнен: $e';

  static const practiceIntro =
      'Слабые места приходят из «Проверки». Запросы кэшируются по предмету, сложности и списку ошибок.';
  static const practiceEasy = 'Легко';
  static const practiceMedium = 'Средне';
  static const practiceHard = 'Сложно';
  static const clearMistakes = 'Очистить ошибки';
  static const generatePractice = 'Сгенерировать';
  static String storedMistakes(int n) => 'Сохранённые ошибки ($n)';
  static const practiceEmpty =
      'Пока пусто — сначала выполните проверку работы.';
  static const nextFreshCache = 'Следующая генерация без кэша.';
  static String generatingPractice(bool force) =>
      force ? 'Новые задания…' : 'Генерируем задания…';
  static const practiceLoadedCache = 'Практика из кэша для этого набора.';
  static const practiceGenerated = 'Сгенерирована новая практика.';
  static String practiceFail(Object e) => 'Не удалось сгенерировать: $e';
  static const mistakesCleared = 'Ошибки по предмету очищены.';

  static String theoryLoadFail(Object e) => 'Не удалось загрузить теорию: $e';

  static const subjectProgressTitle = 'Прогресс';
  static const metricChecks = 'Проверки';
  static const metricPractice = 'Практика';
  static const metricTheory = 'Теория';
  static const metricARate = 'Доля A';
}
