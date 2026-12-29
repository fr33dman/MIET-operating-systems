# Лабораторная работа №7. Безопасность в Linux

[Оригинальная методичка](task.docx).

> Запуск из этой папки — `make run_all` или отдельная команда под условием. [Решения](tasks.sh).

## 1.1. Изучите файл /etc/pam.d/common-password. Настройте политику сложности пароля через pam_pwquality так, чтобы пароль требовал минимум 8 символов, минимум 2 цифры и минимум 2 заглавные буквы. Попробуйте сменить пароль одного из персонажей мультсериала (из лабы 6) на пароль, не соответствующий политике, и убедитесь что система отказывает.

### Задание

Проверить `/etc/pam.d/common-password` и задать `minlen=8 dcredit=-2 ucredit=-2 enforce_for_root` для `pam_pwquality`. Проверить смену пароля на сложный и на слабый через `chpasswd`.

### Выполнение

[Код `run_1_1`](./tasks.sh#L5)

```shell
make run_1_1
```

> **Особенности Docker**
>
> Скрипт меняет настройки PAM и пароль finn только внутри контейнера. Для каждой проверки он создаёт новый тестовый пароль.

### Результат

```
password	requisite			pam_pwquality.so retry=3
password	[success=1 default=ignore]	pam_unix.so obscure use_authtok try_first_pass gost12_512
password	requisite			pam_deny.so
password	required			pam_permit.so
password requisite pam_pwquality.so retry=1 minlen=8 dcredit=-2 ucredit=-2 enforce_for_root
BAD PASSWORD: The password contains less than 2 digits
chpasswd: (user finn) pam_chauthtok() failed, error:
Authentication token manipulation error
chpasswd: (line 1, user finn) password not changed
PAM отклонил слабый пароль.
```

### Вывод

Сложный пароль принят. Слабый пароль PAM отклонил и указал причину — в нём меньше двух цифр. Настройка `enforce_for_root` распространила проверку и на администратора.

## 1.2. Настройте правило auditd, отслеживающее изменения файла /etc/passwd (-p rwa, ключ passwd_changes). Внесите тестовое изменение в файл (например, через chfn) и найдите это событие в журнале с помощью ausearch -k passwd_changes.

### Задание

Сохранить правило `-w /etc/passwd -p rwa -k passwd_changes` и изменить полное имя finn через `chfn`.

### Выполнение

[Код `run_1_2`](./tasks.sh#L19)

```shell
make run_1_2
```

> **Особенности Docker**
>
> Контейнер использует общее с хостом ядро, поэтому скрипт сохраняет правило в файл и не загружает его в ядро. Для проверки через `auditctl` и `ausearch` в учебной ВМ Astra SE с `auditd` подготовлена функция `audit_passwd` в [astra.sh](astra.sh).

### Результат

```
-w /etc/passwd -p rwa -k passwd_changes
26c26
< finn:x:1000:1001:,,,:/home/finn:/bin/bash
---
> finn:x:1000:1001:Finn Mertens,,,:/home/finn:/bin/bash
finn:x:1000:1001:Finn Mertens,,,:/home/finn:/bin/bash
Правило записано. Аудит ядра проверяется в VM, в Docker правило не активируется.
audit_passwd ()
{
    sudo auditctl -w /etc/passwd -p rwa -k passwd_changes;
    sudo chfn -f 'Finn Mertens' finn;
    sudo ausearch -k passwd_changes -i
}
```

### Вывод

Сравнение файлов подтвердило изменение имени на Finn Mertens. Проверка события в журнале аудита остаётся для учебной ВМ.

## 1.3. С помощью aureport --auth --failed проверьте, фиксирует ли аудит неудачные попытки входа. Намеренно введите неверный пароль при попытке su под одним из персонажей и убедитесь что событие появилось в отчёте.

### Задание

Один раз ввести неверный пароль при переходе от finn к jake через `su` и проверить, где зарегистрирован отказ.

### Выполнение

[Код `run_1_3`](./tasks.sh#L30)

```shell
make run_1_3
```

> **Особенности Docker**
>
> В Docker `lastb` читает журнал `btmp`. Для проверки журнала `auditd` в учебной ВМ используйте функцию `audit_auth` из [astra.sh](astra.sh). Она запускает `aureport --auth --failed -i` после неудачного входа.

### Результат

```
Password: su: Authentication failure
jake                                   Tue Dec 29 15:50 - 15:50  (00:00)

btmp begins Tue Dec 29 15:50:04 2026
Проверка отчёта auditd в VM после неудачного su
audit_auth ()
{
    su -c id jake || sudo aureport --auth --failed -i
}
```

### Вывод

Вход отклонён. В `btmp` появилась запись для jake. Наличие события в журнале auditd в контейнере не проверялось.

## 2.1. Создайте каталоги /home/project, /home/project/secret, /home/project/very_secret, /home/project/k1, /home/project/k2. Дайте персонажам мультсериала доступ ко всем директориям, убедитесь что они могут читать и писать.

### Задание

Создать `/home/project` и четыре подкаталога с группой `adventuretime` и режимом 2770. От каждого пользователя записать и прочитать файл в каждом каталоге.

### Выполнение

[Код `run_2_1`](./tasks.sh#L38)

```shell
make run_2_1
```

### Результат

Фрагмент вывода.

```
finn
jake
bmo
marceline
total 16
-rw-r--r-- 1 bmo       adventuretime  4 Dec 29 15:50 bmo
-rw-r--r-- 1 finn      adventuretime  5 Dec 29 15:50 finn
-rw-r--r-- 1 jake      adventuretime  5 Dec 29 15:50 jake
-rw-r--r-- 1 marceline adventuretime 10 Dec 29 15:50 marceline
```

### Вывод

До назначения мандатных меток все четыре пользователя смогли записать и прочитать файлы во всех пяти каталогах. Группа созданных файлов совпала с группой каталога.

## 2.2. Зайдите как adminstd с высоким уровнем целостности. Переименуйте уровни конфиденциальности (for_all, secret, very_secret, very_important) и категории (k1, k2). Настройте диапазоны конфиденциальности для каждого персонажа согласно тем же правилам что в оригинале (два персонажа — по уровням, два — по категориям).

### Задание

В Astra SE войти как adminstd с высокой целостностью и сверить значения `userlev` и `usercat`. Функция `levels` задаёт четыре уровня и две категории.

### Выполнение

[Код `run_2_2`](./tasks.sh#L48)

```shell
make run_2_2
```

> **Особенности Docker**
>
> Мандатные метки в пунктах 2.2–2.5 требуют учебной ВМ Astra SE с включённым PARSEC. В Docker скрипт выводит команды из [astra.sh](astra.sh) и ожидаемые права. Проверку `sudo` в пункте 2.5 он выполняет в контейнере.

### Результат

```
Требуется Astra SE с PARSEC. План для adminstd с высокой целостностью
levels ()
{
    pdp-id;
    sudo userlev -r for_all 0;
    sudo userlev -r secret 1;
    sudo userlev -r very_secret 2;
    sudo userlev -r very_important 3;
    sudo usercat -r k1 0;
    sudo usercat -r k2 1;
    sudo pdpl-user -l 0:1 -c 0:0 finn;
    sudo pdpl-user -l 0:2 -c 0:0 jake;
    sudo pdpl-user -l 0:0 -c 0:k1 bmo;
    sudo pdpl-user -l 0:0 -c 0:k2 marceline
}
```

### Вывод

Для finn и jake выбраны максимальные уровни 1 и 2, для bmo и marceline — категории k1 и k2.

## 2.3. Установите метки на все пять каталогов согласно сценарию (very_important+ccnr на project, secret/very_secret на соответствующие подкаталоги, k1/k2 на категориальные).

### Задание

Для пустых каталогов в Astra SE выполнить функцию `labels` из [astra.sh](astra.sh). Назначить метки через `pdpl-file` и проверить их через `pdp-ls -M`.

### Выполнение

[Код `run_2_3`](./tasks.sh#L53)

```shell
make run_2_3
```

### Результат

```
В Docker нет PARSEC. Команды установки меток для VM
labels ()
{
    sudo pdpl-file 3:0:k1,k2:ccnr /home/project;
    sudo pdpl-file 1:0:0 /home/project/secret;
    sudo pdpl-file 2:0:0 /home/project/very_secret;
    sudo pdpl-file 0:0:k1 /home/project/k1;
    sudo pdpl-file 0:0:k2 /home/project/k2;
    pdp-ls -M /home/project
}
```

### Вывод

Для корня проекта предусмотрена верхняя метка с обеими категориями и флагом `ccnr`. Это позволяет хранить внутри объекты с разными допустимыми метками. В Docker команды показаны без применения.

## 2.4. Войдите под каждым персонажем по очереди и проверьте видимость каталогов, создание файлов и взаимный доступ — повторяя оригинальные проверки (видно ли more secret, можно ли читать/писать).

### Задание

Войти в Astra SE под каждым пользователем с его максимальной меткой, выполнить `check_access` из [astra.sh](astra.sh) и повторить проверку после создания файлов всеми участниками.

### Выполнение

[Код `run_2_4`](./tasks.sh#L59)

```shell
make run_2_4
```

### Результат

```
Ожидаемая матрица при входе с максимальной меткой. В Docker MAC не применяется.
Пользователь   secret  very_secret  k1  k2
finn           RW      —            —   —
jake           R       RW           —   —
bmo            —       —            RW  —
marceline      —       —            —   RW
Фактическая проверка в каждом сеансе VM
check_access ()
{
    pdp-id;
    ls -l /home/project;
    for d in /home/project/{secret,very_secret,k1,k2};
    do
        echo "$d";
        ( umask 007;
        echo "$USER" > "$d/$USER.test" );
        for f in "$d"/*.test;
        do
            cat "$f";
            test -w "$f" && echo "Доступна запись в $f";
        done;
    done
}
```

### Вывод

Это ожидаемые права. Например, jake должен читать данные уровня secret, но записывать только на своём уровне very_secret. Фактическую видимость и взаимный доступ можно проверить только в сеансах PARSEC.

## 2.5. Сделайте одного из персонажей администратором (уровень целостности 63 + sudo) и подтвердите права через sudo команду.

### Задание

Включить finn в группу `sudo`, проверить правила через `visudo -cf /etc/sudoers` и выполнить `sudo id -u`. Для установки уровня целостности 63 в учебной ВМ предусмотрена функция `admin` из [astra.sh](astra.sh).

### Выполнение

[Код `run_2_5`](./tasks.sh#L71)

```shell
make run_2_5
```

### Результат

```
/etc/sudoers: parsed OK
/etc/sudoers.d/README: parsed OK
/etc/sudoers.d/finn: parsed OK
uid=1000(finn) gid=1001(finn) groups=1001(finn),27(sudo),1000(adventuretime)
UID через sudo = 0
В VM дополнительно назначить целостность и войти в новый сеанс
admin ()
{
    sudo usermod -aG sudo finn;
    sudo pdpl-user -i 63 finn;
    sudo pdpl-user finn
}
```

### Вывод

Через sudo получен UID 0. Это подтверждает выполнение проверочной команды от root. Уровень целостности 63 в Docker не устанавливался.

## 3.1. От имени этого персонажа сгенерируйте пару GPG-ключей.

### Задание

От пользователя finn создать временную пару ключей через `gpg --quick-generate-key` и проверить открытый ключ командой `gpg --list-keys`.

### Выполнение

[Код `run_3_1`](./tasks.sh#L88)

```shell
make run_3_1
```

### Результат

Фрагмент вывода.

```
/home/finn/.gnupg/pubring.kbx
-----------------------------
pub   rsa2048 2026-12-29 [SCE] [expires: 2026-12-30]
      3A583EF4ACF84BE0D9B5D9C7CDA731A182CE15DC
uid           [ultimate] Finn <finn@lab.invalid>
```

### Вывод

Для Finn создан ключ RSA длиной 2048 бит со сроком действия один день. Закрытая часть осталась в домашнем каталоге пользователя внутри временного контейнера.

## 3.2. Создайте файл с «секретным» содержимым (например, текст из /home/project/very_secret) и зашифруйте его собственным открытым ключом персонажа.

### Задание

Создать `secret.txt` и выполнить `gpg --encrypt --recipient finn@lab.invalid --output secret.gpg secret.txt`.

### Выполнение

[Код `run_3_2`](./tasks.sh#L94)

```shell
make run_3_2
```

### Результат

```
-rw-r--r-- 1 finn finn 368 Dec 29 15:50 secret.gpg
-rw------- 1 finn finn  26 Dec 29 15:50 secret.txt
```

### Вывод

Рядом с исходным текстом появился файл `secret.gpg`. Для расшифровки потребуется закрытый ключ получателя.

## 3.3. Подпишите файл цифровой подписью (--detach-sign) для подтверждения авторства. Проверьте подпись через --verify.

### Задание

Создать отдельную подпись через `gpg --detach-sign -o secret.sig secret.txt` и проверить `gpg --verify secret.sig secret.txt`.

### Выполнение

[Код `run_3_3`](./tasks.sh#L102)

```shell
make run_3_3
```

### Результат

```
gpg: Signature made Tue Dec 29 15:50:08 2026 MSK
gpg:                using RSA key 3A583EF4ACF84BE0D9B5D9C7CDA731A182CE15DC
gpg: Good signature from "Finn <finn@lab.invalid>" [ultimate]
```

### Вывод

Сообщение `Good signature` подтверждает, что подпись соответствует файлу и проверена открытым ключом Finn.

## 3.4. Расшифруйте файл обратно и убедитесь что содержимое не повреждено.

### Задание

Выполнить `gpg --decrypt -o restored.txt secret.gpg` и сравнить файлы командой `diff -s secret.txt restored.txt`.

### Выполнение

[Код `run_3_4`](./tasks.sh#L109)

```shell
make run_3_4
```

### Результат

```
gpg: encrypted with 2048-bit RSA key, ID CDA731A182CE15DC, created 2026-12-29
      "Finn <finn@lab.invalid>"
Files secret.txt and restored.txt are identical
```

### Вывод

После расшифровки `diff` не нашёл различий. Содержимое восстановлено полностью.

## Контрольные вопросы

1. **Идентификация** сообщает логин, **аутентификация** подтверждает личность, **авторизация** проверяет разрешение на действие. Верный пароль позволяет войти, но права на чужой файл могут отсутствовать.
2. **PAM** позволяет менять способ проверки без переделки приложений. Отказ required сохраняется до конца стека, requisite сразу прекращает проверку, успех sufficient завершает её при отсутствии предыдущих обязательных отказов. Optional обычно влияет на результат только при отсутствии других решающих модулей.
3. **Аудит** связывает события ядра с идентификаторами субъекта, объектами и результатом вызовов. Локальные журналы сами по себе не защищены от root. Для защиты применяют блокировку правил, отдельные полномочия и удалённое хранение.
4. **MAC** вводит общую политику меток. Владелец не может открыть доступ в нарушение этой политики обычным chmod.
5. **Симметричное шифрование** использует общий секрет и быстро обрабатывает данные. Асимметричное использует пару ключей. В гибридной схеме сеансовый ключ защищают открытым ключом получателя, а содержимое шифруют сеансовым ключом.
6. **GPG** шифрует для обладателя закрытого ключа получателя. Подпись создаётся закрытым ключом автора, а проверяется его открытым ключом. Она подтверждает целостность и авторство при доверии к привязке ключа.
