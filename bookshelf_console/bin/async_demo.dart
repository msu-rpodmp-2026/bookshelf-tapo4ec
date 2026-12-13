import 'dart:async';

void main() async {
  print('--- ЗАДАНИЕ 1: Порядок выполнения асинхронного кода ---');
  print('A');
  Future(() => print('B'));
  Future.delayed(Duration.zero, () => print('C'));
  Future.value(0).then((_) => print('D'));
  scheduleMicrotask(() => print('E'));
  print('F');

  // Ждем, чтобы все Future и микрозадачи успели выполниться
  await Future.delayed(const Duration(seconds: 1));

  print('\n--- ЗАДАНИЕ 2: Future, async/await и Future.wait ---');
  final sw = Stopwatch()..start();

  // 1. Последовательный вызов
  print('Последовательный запуск:');
  await slowTask('Задача 1', 1);
  await slowTask('Задача 2', 1);
  await slowTask('Задача 3', 1);
  sw.stop();
  print('Время последовательного выполнения: ${sw.elapsedMilliseconds} мс\n');

  sw.reset();

  // 2. Параллельный вызов через Future.wait
  print('Параллельный запуск (Future.wait):');
  await Future.wait([
    slowTask('Задача 1', 1),
    slowTask('Задача 2', 1),
    slowTask('Задача 3', 1),
  ]);
  sw.stop();
  print('Время параллельного выполнения: ${sw.elapsedMilliseconds} мс\n');

  // 3. Timeout
  try {
    await slowTask('Очень долгая задача', 5)
        .timeout(const Duration(seconds: 2));
  } on TimeoutException {
    print('Задача прервана по тайм-ауту (прошло 2 секунды).');
  }
  print('\n--- Задание 2 (доп): Future.any ---');
  // Future.any возвращает результат ТОЛЬКО первой завершившейся задачи
  final winner = await Future.any([
    slowTask('Быстрая задача', 1), // Завершится через 1 сек
    slowTask('Медленная задача', 3), // Завершится через 3 сек
  ]);
  print('Future.any вернул результат от: $winner');

  print('\n--- Задание 2 (доп): Забытый await ---');
  // Без await мы просто запускаем Future, но не ждем его завершения
  slowTask('Задача без await', 2);
  print('Этот текст выведется СРАЗУ, не дожидаясь завершения slowTask!');
  print(
      '(Смотрим в консоль: сообщение "Выполнено: Задача без await" появится только через 2 секунды)');

  // Ждем немного, чтобы фоновые задачи успели завершиться перед выходом
  await Future.delayed(const Duration(seconds: 4));
}

Future<String> slowTask(String name, int seconds) async {
  await Future.delayed(Duration(seconds: seconds));
  print('Выполнено: $name');
  return name;
}
