# Task Manager CI/CD — вариант 6

Исходные Java-классы и тесты извлечены из all_code Java.docx преподавателя. Конфигурация Maven, Jenkinsfile, ci.yml и скрипт smoke-test составлены по двум методическим пособиям. Java 21, Spring Boot 3.5.16, JaCoCo 0.8.15. 14 модульных и 11 интеграционных тестов по исходному коду. Фактический результат определяется запуском Maven.

## 1. Локальная проверка (PowerShell)

```powershell
java -version
mvn -version
git --version
mvn -B -ntp clean verify
mvn -B -ntp surefire-report:report-only
Get-ChildItem target/surefire-reports/TEST-*.xml
Get-ChildItem target/failsafe-reports/TEST-*.xml
Test-Path target/site/jacoco/index.html
Get-ChildItem target/*.jar
java -jar target/task-manager-cicd-1.0.0.jar
```

В другом терминале: `powershell -ExecutionPolicy Bypass -File scripts/smoke-test.ps1`. Остановить приложение Ctrl+C. Если порт 8080 занят, запустить JAR с `--server.port=8081` и передать скрипту `-BaseUrl http://localhost:8081`.

## 2. Git

Создать новый пустой репозиторий task-manager-cicd на GitHub (без README), затем выполнить в корне проекта:

```powershell
git init -b main
git add .
git commit -m "Add Task Manager CI pipelines, variant 6"
$repo = Read-Host 'HTTPS URL of your new GitHub repository'
git remote add origin $repo
git push -u origin main
```

## 3. Jenkins

Использовать существующий Jenkins Controller (из предыдущей работы). В Manage Jenkins → Nodes создать Permanent Agent с именем windows-java21-agent, одним executor, удалённым корнем C:/JenkinsAgent, меткой windows-java21-agent, Launch agent by connecting it to the controller. Запустить agent.jar на Windows по точной команде, которую покажет Jenkins; секрет не включать в отчёт. Агенту должны быть доступны Java 21, Maven и Git через PATH. При локальном Controller допустим отдельный процесс агента на том же ПК; если преподаватель требует физически удалённый компьютер, подключить агент на другой машине.

Создать Pipeline task-manager-cicd-jenkins, Definition: Pipeline script from SCM, SCM: Git, Repository URL: URL созданного репозитория, branch: */main, Script Path: Jenkinsfile. Для приватного репозитория настроить Credentials. Выполнить Build Now, затем Build with Parameters с SIMULATE_MISSING_JAR=false. Снять Stage View, Console Output, Test Result, Artifacts. Скачать JAR. Затем запустить с SIMULATE_MISSING_JAR=true: ожидается FAILURE на Verify JAR, отчёты сохраняются, JAR не архивируется. Повторить с false. Для Poll SCM создать обычный коммит и проверить автоматический запуск (H/5). Не публиковать токены и секрет агента.

## 4. GitHub Actions

После push проверить Actions → Java Application CI. На успешном запуске открыть verify, журнал Maven, скачать test-reports-windows и task-manager-jar. Запустить Run workflow с run_docker=false. Для PR создать ветку feature/concurrency-check, изменить README, push, открыть PR в main. Быстро отправить два дополнительных коммита в эту же ветку, пока предыдущий PR run ещё выполняется. Проверить отмену предыдущего PR run, одинаковую группу java-ci-pr-N и отдельную группу push. Если запуск успел закончиться, повторить опыт. Для негативного теста создать ветку feature/negative-test, временно заменить `assertEquals(1L, created.id());` на `assertEquals(999L, created.id());` в TaskServiceTest.java, commit/push. Убедиться в failure, наличии отчётов и отсутствии JAR. Вернуть исходное утверждение, commit/push, проверить success; не сливать ошибочный коммит в main. Docker необязателен: Run workflow с run_docker=true запускает сборку и HTTP-проверку контейнера после verify.

## 5. Доказательства

Сохранить реальные скриншоты: локальное mvn clean verify, список отчётов и JaCoCo; REST smoke test; Jenkins Nodes, SCM, Stage View, Console Output, Test Result, Artifacts, отрицательный запуск, восстановление, Poll SCM; GitHub Actions push/ручной запуск, журнал verify, оба артефакта, PR concurrency (cancelled и success), отрицательный тест и восстановление; запуск скачанного JAR. Фактические количества тестов, покрытие, SHA и время брать из журналов, не из ожидаемых значений. Сравнить Jenkins и GitHub Actions на одном commit.

Variant 6: concurrency verification.

Concurrency verification: first update.

Concurrency verification: second update.
