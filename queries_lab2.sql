-- 1. Вывести номера путей, занятых в предыдущий день многосекционными трамваями
SELECT DISTINCT o.track_number
FROM track_occupancy o
JOIN trams t ON o.tram_number = t.tram_number
WHERE t.sections_count > 1
  AND DATE(o.arrival_time) = CURRENT_DATE - INTERVAL '1 day';

-- 2. Вывести информацию о многосекционных трамваях, где количество тележек меньше 2 на одну секцию
SELECT *
FROM trams
WHERE sections_count > 1
  AND bogies_count < 2 * sections_count;

-- 3. Создать таблицу, содержащую данные 1 запроса с указанием даты и времени выезда из депо
SELECT t.tram_number,
       t.model,
       t.sections_count,
       o.track_number,
       o.departure_time
INTO tram_departures
FROM track_occupancy o
JOIN trams t ON o.tram_number = t.tram_number
WHERE t.sections_count > 1
  AND DATE(o.arrival_time) = CURRENT_DATE - INTERVAL '1 day';

-- 4. Добавить в созданную таблицу трамваи, модель которых представляет собой два повторяющихся набора символов через «-»
INSERT INTO tram_departures (tram_number, model, sections_count, track_number, departure_time)
SELECT t.tram_number,
       t.model,
       t.sections_count,
       o.track_number,
       o.departure_time
FROM trams t
LEFT JOIN track_occupancy o ON t.tram_number = o.tram_number
WHERE t.model ~ '^(.+)-\1$';

-- 5. В созданной таблице перенести время выезда всех трамваев на 2 часа, а ни разу не выезжавшим проставить текущие дату и время
UPDATE tram_departures
SET departure_time = CASE
    WHEN departure_time IS NOT NULL THEN departure_time + INTERVAL '2 hours'
    ELSE CURRENT_TIMESTAMP
END;

-- 6. Удалить из созданной таблицы все односекционные трамваи
DELETE FROM tram_departures
WHERE sections_count = 1;

-- 7. Посчитать количество выездов из депо в месяц для каждого трамвая
SELECT tram_number,
       DATE_TRUNC('month', departure_time) AS departure_month,
       COUNT(departure_time) AS departures_count
FROM track_occupancy
WHERE departure_time IS NOT NULL
GROUP BY tram_number, DATE_TRUNC('month', departure_time)
ORDER BY tram_number, departure_month;
