const uk = {
  code: (c) => `Код підтвердження: <code>${c}</code>\n\nВведіть його в Air Monitor протягом 10 хвилин. Якщо ви не підключали сповіщення, просто не зважайте.`,
  badLink: 'Посилання вже не діє. Відкрийте Air Monitor → Налаштування → Telegram і натисніть «Підключити» ще раз.',
  hello: 'Я надсилаю сповіщення Air Monitor про ціни на авіаквитки.\n\nЩоб підключити: Air Monitor → Налаштування → Telegram → «Підключити».\n/stop вимикає сповіщення.',
  stopped: 'Сповіщення вимкнено. Увімкнути знову можна в Air Monitor.',
  notLinked: 'Сповіщення й так не підключені.',
  busy: 'Зараз не виходить. Спробуйте за хвилину.',
};
const en = {
  code: (c) => `Confirmation code: <code>${c}</code>\n\nEnter it in Air Monitor within 10 minutes. If you did not ask for this, ignore the message.`,
  badLink: 'This link is no longer valid. Open Air Monitor → Settings → Telegram and choose Connect again.',
  hello: 'I send Air Monitor airfare alerts.\n\nTo connect: Air Monitor → Settings → Telegram → Connect.\n/stop turns alerts off.',
  stopped: 'Alerts are off. You can turn them on again in Air Monitor.',
  notLinked: 'Alerts are not connected.',
  busy: 'This does not work right now. Try again in a minute.',
};

export const textsFor = (language) => (String(language ?? 'uk').startsWith('uk') ? uk : en);
