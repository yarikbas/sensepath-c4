workspace "SensePath" "Модель C4 системи просторового та інформаційного асистування незрячих користувачів (ЛР № 8)" {

    !impliedRelationships false

    model {
        // Особи - основний актор ЛР № 6 і зацікавлена сторона ST-02 (ЛР № 1)
        user = person "Користувач" "Повністю незрячий користувач (ST-01): шукає предмети голосом і змінює налаштування в клієнті"
        admin = person "Адміністратор Сервісу SensePath" "Адмініструє зовнішню платформу (ST-02): версії моделей і облікові записи"

        // Зовнішні системи - другорядний актор ЛР № 6 і засоби доступності (QR-03)
        es01 = softwareSystem "Сервіс SensePath (ES-01)" "Зберігає конфігурацію, синхронізує клієнти, видає пакети моделей, приймає навчальні набори й установлює їхній статус" "External"
        a11y = softwareSystem "Засоби доступності ОС" "Екранні озвучувачі TalkBack, VoiceOver, NVDA" "External"

        sp = softwareSystem "SensePath" "Пошук предметів за голосовою командою з голосовими й тактильними підказками, персональні об'єкти, налаштування через клієнти" {
            client = container "Клієнт налаштувань" "Доступний інтерфейс зміни конфігурації й згоди на передавання навчальних наборів (UC-09, UC-10)" "Dart, Flutter (Android, iOS, Windows, веб)"
            app = container "Застосунок пристрою" "Голосові команди, розпізнавання об'єктів, пошук предмета, підказки, перевірка й застосування конфігурації" "Python 3.12" {
                group "Шар взаємодії" {
                    voiceUi = component "Голосовий інтерфейс" "Приймає фразу після натискання кнопки, відтворює голосові підказки й стан готовності (UC-01, UC-03, UC-05, UC-08)" "Python, PyAudio, Piper TTS"
                    settingsApi = component "API налаштувань" "Перевіряє токен сесії й приймає запити клієнта (UC-09, UC-10, QR-06)" "FastAPI router, PyJWT"
                }
                group "Шар застосунку й домену" {
                    searchCtl = component "Керування пошуком" "Координує пошук предмета від команди до підказки (UC-04 - UC-07)" "Python-модуль"
                    recognizer = component "Розпізнавання команд" "Визначає назву предмета у фразі офлайн (UC-03, FR-02)" "Python, Vosk"
                    frameAnalyzer = component "Аналіз кадрів" "Отримує об'єкти кадру, знаходить ціль, оцінює положення, робить зображення" "Python, Picamera2, ONNX Runtime"
                    hintGen = component "Генератор підказок" "Формує голосові й тактильні підказки та повідомлення про невизначеність (FR-07, FR-11)" "Python-модуль"
                    objectCtl = component "Керування персональними об'єктами" "Збирає приклади, формує навчальний набір і передає його ES-01 за згодою користувача (UC-08, UC-10)" "Python-модуль"
                    configCtl = component "Керування конфігурацією" "Виконує самоперевірку під час запуску, координує зміну конфігурації й обмін з ES-01 (UC-01, UC-09)" "Python-модуль"
                    validator = component "Перевірка конфігурації" "Перевіряє підпис пакетів, застосовує нову версію або відновлює попередню (UC-02, QR-05, QR-07)" "Python, cryptography (Ed25519)"
                }
                group "Шар інфраструктури" {
                    repos = component "Репозиторії" "Реалізують IProfileRepository, ICommandRepository, IModelRepository, ITechnicalLog (патерн Repository)" "SQLAlchemy, pathlib"
                    es01Adapter = component "Адаптер Сервісу ES-01" "Реалізує IModelService: перетворює виклики на запити API ES-01 (патерн Adapter)" "Python, httpx"
                    bleAdapter = component "Адаптер браслетів" "Реалізує ITactileOutput: передає вібраційні шаблони браслетам (патерн Adapter)" "Python, bleak (BLE)"
                }
            }
            db = container "База даних sensepath" "Користувачі, профілі, моделі, персональні об'єкти, навчальні набори, журнали команд і подій, стани конфігурації" "MySQL 8.4" "Database"
            files = container "Сховище файлів" "Зображення предметів (D5), пакети моделей і резервна версія конфігурації" "Файлова система ext4" "FileStore"
            firmware = container "Прошивка браслета" "Перетворює отриманий шаблон на вібрацію напрямку й відстані (FR-07)" "C++, ESP-IDF"
        }

        // Рівень 1 - системний контекст (без технологій)
        user -> sp "Шукає предмети голосом і змінює налаштування"
        sp -> user "Надає голосові й тактильні підказки"
        sp -> es01 "Отримує пакети моделей, синхронізує конфігурацію, передає навчальні набори"
        sp -> a11y "Передає назви, ролі й стани елементів інтерфейсу"
        a11y -> user "Озвучує елементи інтерфейсу клієнта"
        admin -> es01 "Публікує перевірені версії моделей, керує обліковими записами"

        // Рівень 2 - контейнери
        user -> app "Подає голосові команди" "Мікрофон, кнопка"
        app -> user "Відтворює голосові підказки" "Навушники"
        user -> client "Змінює налаштування" "Сенсорний екран, клавіатура"
        client -> a11y "Передає назви, ролі й стани елементів" "API доступності ОС"
        client -> app "Передає зміни конфігурації з токеном сесії" "JSON/HTTPS (Wi-Fi)"
        client -> es01 "Входить в обліковий запис, отримує синхронізовану конфігурацію" "JSON/HTTPS, WebSocket"
        app -> es01 "Запитує пакети моделей, передає навчальні набори" "JSON/HTTPS"
        app -> es01 "Передає нову конфігурацію для синхронізації" "JSON/HTTPS" "Async"
        app -> db "Читає й записує дані" "SQL/TCP"
        app -> files "Зберігає зображення й пакети моделей" "Файловий ввід-вивід"
        app -> firmware "Передає тактильні підказки" "BLE GATT" "Async"
        firmware -> user "Передає вібраційні сигнали" "Вібромотори"

        // Рівень 3 - компоненти застосунку пристрою
        user -> voiceUi "Називає предмет" "Мікрофон, кнопка"
        voiceUi -> user "Відтворює голосову підказку" "Навушники"
        client -> settingsApi "Надсилає запити з токеном сесії" "JSON/HTTPS (Wi-Fi)"
        voiceUi -> searchCtl "Передає фразу пошуку"
        voiceUi -> objectCtl "Передає команду «запам'ятати предмет»"
        voiceUi -> configCtl "Запускає самоперевірку, отримує стан готовності"
        settingsApi -> configCtl "Передає зміни конфігурації"
        settingsApi -> objectCtl "Передає згоду на передавання навчального набору"
        searchCtl -> recognizer "Розпізнає назву предмета"
        objectCtl -> recognizer "Розпізнає назву об'єкта"
        searchCtl -> frameAnalyzer "Шукає ціль, оцінює положення"
        objectCtl -> frameAnalyzer "Отримує кадри з предметом"
        configCtl -> frameAnalyzer "Перевіряє камеру"
        searchCtl -> hintGen "Замовляє підказки"
        configCtl -> validator "Перевіряє й застосовує нову версію"
        searchCtl -> repos "Читає профіль, зберігає запис команди"
        objectCtl -> repos "Зберігає об'єкт і навчальний набір"
        configCtl -> repos "Зберігає профіль і подію журналу"
        validator -> repos "Зберігає перевірені пакети"
        configCtl -> es01Adapter "Запитує відсутні пакети моделей"
        configCtl -> es01Adapter "Передає конфігурацію для синхронізації" "" "Async"
        objectCtl -> es01Adapter "Передає навчальний набір, отримує його статус"
        configCtl -> bleAdapter "Перевіряє зв'язок із браслетами"
        hintGen -> bleAdapter "Передає тактильну підказку" "" "Async"
        repos -> db "Читає й записує дані" "SQL/TCP"
        repos -> files "Читає й записує файли" "Файловий ввід-вивід"
        es01Adapter -> es01 "Запитує пакети моделей, передає навчальні набори" "JSON/HTTPS"
        es01Adapter -> es01 "Передає конфігурацію для синхронізації" "JSON/HTTPS" "Async"
        bleAdapter -> firmware "Надсилає вібраційний шаблон" "BLE GATT" "Async"

        // Розгортання
        prod = deploymentEnvironment "Production" {
            deploymentNode "Смартфон або ПК користувача" "" "Android, iOS, Windows або веб-браузер" {
                clientInst = containerInstance client
            }
            deploymentNode "Носимий пристрій SensePath" "" "Камера, мікрофон, кнопка, навушники" {
                deploymentNode "Обчислювальний модуль" "" "Raspberry Pi 5 (8 ГБ), Raspberry Pi OS 64-bit, systemd" {
                    ap = infrastructureNode "Точка доступу Wi-Fi" "Локальна мережа пристрою для клієнтів, працює без Інтернету" "hostapd, WPA3"
                    appInst = containerInstance app
                    deploymentNode "СКБД" "" "MySQL 8.4 Community Server" {
                        dbInst = containerInstance db
                    }
                    deploymentNode "Накопичувач" "" "NVMe SSD 256 ГБ, ext4" {
                        filesInst = containerInstance files
                    }
                }
            }
            deploymentNode "Тактильний браслет" "" "ESP32-C3, BLE 5.0" "" 2 {
                fwInst = containerInstance firmware
            }
        }
        clientInst -> ap "Підключається до локальної мережі пристрою" "Wi-Fi, WPA3"
        // зв'язок екземплярів копіюється із зв'язку контейнерів без тегів, тому тег Async задано повторно
        !relationships "appInst->fwInst" {
            tags "Async"
        }
    }

    views {
        systemContext sp "Context" "Діаграма системного контексту" {
            include *
            include admin
            autoLayout lr
        }

        container sp "Containers" "Діаграма контейнерів" {
            include *
            // зв'язок показано на діаграмі контексту
            exclude relationship==a11y->user
            autoLayout tb
        }

        component app "Components" "Діаграма компонентів контейнера Застосунок пристрою" {
            include *
            // зв'язки показано на діаграмі контейнерів
            exclude relationship==user->client
            exclude relationship==client->es01
            exclude relationship==firmware->user
            autoLayout tb
        }

        dynamic sp "UC09" "Динамічна діаграма UC-09 «Змінити конфігурацію»" {
            user -> client "Підтверджує вибрані зміни"
            client -> app "Передає зміни конфігурації з токеном сесії"
            app -> db "Читає чинний профіль і встановлені моделі"
            app -> es01 "Запитує відсутні пакети моделей"
            app -> files "Зберігає перевірені пакети моделей (UC-02)"
            app -> db "Зберігає нову версію профілю, стан і подію журналу"
            app -> es01 "Передає нову конфігурацію для синхронізації"
            client -> es01 "Отримує синхронізовану конфігурацію"
            autoLayout lr
        }

        deployment sp prod "Deployment" "Діаграма розгортання, середовище Production" {
            include *
            autoLayout tb
        }

        styles {
            element "Person" {
                color #ffffff
                shape Person
                background #08427b
            }
            element "Software System" {
                color #ffffff
                background #438dd5
            }
            element "External" {
                background #8b8b8b
            }
            element "Container" {
                color #ffffff
                background #438dd5
            }
            element "Database" {
                shape Cylinder
            }
            element "FileStore" {
                shape Folder
            }
            element "Component" {
                background #b7d6f4
                color #000000
            }
            element "Infrastructure Node" {
                background #e5e5e5
                color #000000
            }
            relationship "Relationship" {
                style dashed
            }
            relationship "Async" {
                style dotted
            }
        }
    }

}
