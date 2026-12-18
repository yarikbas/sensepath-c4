# SensePath – модель C4 (ЛР № 8, «Проєктування інформаційних систем»)

Архітектурна модель системи SensePath за нотацією C4, описана мовою Structurizr DSL.

## Склад репозиторію

- `workspace.dsl` – модель і всі п'ять подань: контекст, контейнери, компоненти, динамічне подання UC-09, розгортання (Production).
- `docs/ADR-01.md` – `docs/ADR-04.md` – записи архітектурних рішень.
- `docs/ЛР7-уточнення.md` – зміни до проєктної діаграми класів ЛР № 7, виявлені на рівні компонентів.
- `docs/validation.txt` – результат перевірки `workspace.dsl`: елементи й зв'язки кожного подання.
- `diagrams/` – рисунки 1–10 звіту, експортовані зі Structurizr local v2026.10.26 (світла тема, з назвою й описом подання): непарні номери – діаграми, парні – їхні легенди.
- `tools/Dump.java` – програма перевірки `workspace.dsl` на основі бібліотеки structurizr-dsl 5.0.3.

## Як відкрити модель у Structurizr local (потрібен Docker)

PowerShell, у теці репозиторію:

    docker pull structurizr/structurizr
    docker run -it --rm -p 8080:8080 -v "${PWD}:/usr/local/structurizr" structurizr/structurizr local

Командний рядок Windows (cmd), у теці репозиторію:

    docker run -it --rm -p 8080:8080 -v "%cd%":/usr/local/structurizr structurizr/structurizr local

Потім відкрити http://localhost:8080 у браузері. Якщо порт 8080 зайнятий, замінити `-p 8080:8080` на `-p 8090:8080` і відкрити http://localhost:8090.

## Як експортувати рисунки

1. Відкрити подання й натиснути кнопку експорту (іконка картинки на панелі).
2. Виділити всі подання, поставити галочку Download і натиснути «Export as PNG».
3. Для кожного подання Structurizr збереже два файли: діаграму і легенду (`…-key.png`).

Усі подання розставлено автоматично (`autoLayout`), тому після зміни `workspace.dsl` достатньо оновити сторінку й експортувати рисунки ще раз.

## Перевірка без браузера

    javac -cp "lib/*" tools/Dump.java
    java -cp "lib/*:tools" Dump workspace.dsl     # перелік елементів і зв'язків, як у docs/validation.txt

де `lib/` – бібліотеки structurizr-dsl 5.0.3 та її залежності з Maven Central.
