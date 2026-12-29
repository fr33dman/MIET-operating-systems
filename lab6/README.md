# Лабораторная работа №6. Учётные записи. Дискреционные права

[Оригинальная методичка](task.docx).

> Запуск из этой папки — `make run_all` или отдельная команда под условием. [Решения](tasks.sh).

## 1.1. Создайте четырёх пользователей с именами ваших любимых персонажей мультсериала, используя adduser и useradd (по двое каждой командой) — для каждого создайте домашний каталог и укажите оболочку bash. Создайте группу с названием мультсериала и добавьте всех пользователей в неё. Убедитесь что пользователи и группа созданы корректно.

### Задание

Создать finn и jake через `adduser`, bmo и marceline через `useradd`. Выдать каждому домашний каталог и Bash, добавить всех в группу `adventuretime` и проверить `id`.

### Выполнение

[Код `run_1_1`](./tasks.sh#L4) · [users.sh](./users.sh#L2)

```shell
make run_1_1
```

### Результат

```
uid=1000(finn) gid=1001(finn) groups=1001(finn),1000(adventuretime)
finn:x:1000:1001:,,,:/home/finn:/bin/bash
uid=1001(jake) gid=1002(jake) groups=1002(jake),1000(adventuretime)
jake:x:1001:1002:,,,:/home/jake:/bin/bash
uid=1002(bmo) gid=1003(bmo) groups=1003(bmo),1000(adventuretime)
bmo:x:1002:1003::/home/bmo:/bin/bash
uid=1003(marceline) gid=1004(marceline) groups=1004(marceline),1000(adventuretime)
marceline:x:1003:1004::/home/marceline:/bin/bash
adventuretime:x:1000:finn,jake,bmo,marceline
```

### Вывод

У четырёх пользователей разные UID, домашние каталоги и основные группы. Общая дополнительная группа `adventuretime` имеет GID 1000.

## 1.2. Изучите файлы /etc/passwd, /etc/group и /etc/shadow. Найдите в них строки, соответствующие созданным пользователям и группе. Объясните назначение каждого поля найденных строк.

### Задание

Посмотреть записи пользователей через `getent passwd`, `getent group` и `getent shadow`. Скрыть поле пароля.

### Выполнение

[Код `run_1_2`](./tasks.sh#L8)

```shell
make run_1_2
```

### Результат

```
finn:x:1000:1001:,,,:/home/finn:/bin/bash
jake:x:1001:1002:,,,:/home/jake:/bin/bash
bmo:x:1002:1003::/home/bmo:/bin/bash
marceline:x:1003:1004::/home/marceline:/bin/bash
passwd — логин, ссылка на shadow, UID, GID, комментарий, домашний каталог, оболочка.
adventuretime:x:1000:finn,jake,bmo,marceline
finn:x:1001:
jake:x:1002:
bmo:x:1003:
marceline:x:1004:
group — имя, пароль группы, GID, дополнительные участники.
finn:[скрыто]:20816:0:99999:7:::
jake:[скрыто]:20816:0:99999:7:::
bmo:[скрыто]:20816:0:99999:7:::
marceline:[скрыто]:20816:0:99999:7:::
shadow — логин, хеш или блокировка, день смены, минимум, максимум, предупреждение, неактивность, окончание, резерв.
```

### Вывод

Поле `x` в `passwd` указывает на хранение данных пароля в `shadow`. По UID и GID система различает владельцев и основные группы, а список в `group` показывает дополнительное членство.

## 1.3. С помощью chage -l изучите параметры срока действия пароля для одного из созданных пользователей. Установите для всех четырёх пользователей различные параметры срока действия пароля и учётной записи (можно взять за основу день и месяц вашего рождения, чтобы значения у всех студентов отличались). Проверьте результат через chage -l.

### Задание

Проверить `chage -l finn`, задать каждому пользователю сроки через `chage -m … -M … -W … -E …` и снова вывести настройки.

### Выполнение

[Код `run_1_3`](./tasks.sh#L18)

```shell
make run_1_3
```

### Результат

```
Last password change					: Dec 29, 2026
Password expires					: never
Password inactive					: never
Account expires						: never
Minimum number of days between password change		: 0
Maximum number of days between password change		: 99999
Number of days of warning before password expires	: 7
finn
Last password change					: Dec 29, 2026
Password expires					: Jan 28, 2027
Password inactive					: never
Account expires						: Dec 29, 2027
Minimum number of days between password change		: 1
Maximum number of days between password change		: 30
Number of days of warning before password expires	: 2
jake
Last password change					: Dec 29, 2026
Password expires					: Feb 27, 2027
Password inactive					: never
Account expires						: Dec 29, 2028
Minimum number of days between password change		: 2
Maximum number of days between password change		: 60
Number of days of warning before password expires	: 4
bmo
Last password change					: Dec 29, 2026
Password expires					: Mar 29, 2027
Password inactive					: never
Account expires						: Dec 29, 2029
Minimum number of days between password change		: 3
Maximum number of days between password change		: 90
Number of days of warning before password expires	: 6
marceline
Last password change					: Dec 29, 2026
Password expires					: Apr 28, 2027
Password inactive					: never
Account expires						: Dec 29, 2030
Minimum number of days between password change		: 4
Maximum number of days between password change		: 120
Number of days of warning before password expires	: 8
```

### Вывод

Максимальный возраст пароля составил 30, 60, 90 и 120 дней соответственно. Срок действия самой учётной записи задаётся отдельно параметром `-E`.

## 2.1. От имени основного пользователя создайте каталог lab6 в /home с правами на чтение, запись и вход для всех. Внутри, от имени первого персонажа, создайте файл file1.txt с правами: владелец — чтение и запись, группа — только чтение, остальные — без доступа. Проверьте доступ к файлу от имени второго и третьего персонажей. Включите второго персонажа в группу первого и повторите проверку.

### Задание

Создать `file1.txt` с режимом 640 от имени finn. Проверить чтение от jake и bmo до и после `usermod -aG finn jake`.

### Выполнение

[Код `run_2_1`](./tasks.sh#L30)

```shell
make run_2_1
```

### Результат

```
-rw-r----- 1 finn finn 23 Dec 29 15:49 file1.txt
cat: file1.txt: Permission denied
Отказ, как ожидалось: jake cat file1.txt
cat: file1.txt: Permission denied
Отказ, как ожидалось: bmo cat file1.txt
Привет от Finn
Отказ, как ожидалось: jake test -w file1.txt
cat: file1.txt: Permission denied
Отказ, как ожидалось: bmo cat file1.txt
```

### Вывод

В новом сеансе jake прочитал файл, но записать данные не смог. У bmo доступ не появился. Режим 640 разрешает группе только чтение.

## 2.2. От имени основного пользователя создайте file2.txt в lab6, назначьте группой созданную группу мультсериала. Проверьте доступ от имени разных персонажей.

### Задание

Создать `file2.txt` с группой `adventuretime` и режимом 660. Попросить каждого из четырёх пользователей дописать и прочитать свой логин.

### Выполнение

[Код `run_2_2`](./tasks.sh#L42)

```shell
make run_2_2
```

### Результат

```
finn
jake
bmo
marceline
-rw-rw---- 1 root adventuretime 24 Dec 29 15:49 file2.txt
```

### Вывод

Все четыре записи прошли. Хотя владелец файла — root, члены общей группы получили права чтения и записи.

## 2.3. Создайте каталог dir1 с правами 777. Добавьте туда файл от имени одного персонажа, попробуйте удалить его от имени другого. Установите Sticky Bit на каталог и повторите попытку — что изменилось?

### Задание

В каталоге 777 создать файл от finn и удалить его от jake. Повторить опыт после `chmod +t dir1`.

### Выполнение

[Код `run_2_3`](./tasks.sh#L51)

```shell
make run_2_3
```

### Результат

```
removed 'dir1/a'
rm: cannot remove 'dir1/a': Operation not permitted
Отказ, как ожидалось: jake rm -f dir1/a
removed 'dir1/a'
```

### Вывод

До установки sticky bit jake смог удалить файл. После установки удаление от jake завершилось отказом, а у владельца finn получилось.

## 2.4. Создайте каталог dir2, установите на него SGID. Создайте внутри файл от имени одного персонажа и проверьте, какой группе он принадлежит.

### Задание

Установить группу `adventuretime` и режим 2777 для `dir2`. Создать внутри файл от finn и проверить владельца и группу через `stat`.

### Выполнение

[Код `run_2_4`](./tasks.sh#L62)

```shell
make run_2_4
```

### Результат

```
dir2 drwxrwsrwx root:adventuretime
dir2/a -rw-r--r-- finn:adventuretime
```

### Вывод

Файл принадлежит finn, но получил группу каталога `adventuretime`. Эту группу передал бит SGID.

## 3.1. Создайте каталог /home/shared_dir так, чтобы: удаление файлов было ограничено владельцами, новые файлы наследовали группу каталога, а одному из персонажей были явно предоставлены права на чтение и запись через ACL независимо от стандартных прав.

### Задание

Создать `/home/shared_dir` с режимом 3750. Через `setfacl` дать участникам доступ к каталогу, добавить наследуемое правило для bmo и проверить `getfacl`.

### Выполнение

[Код `run_3_1`](./tasks.sh#L70)

```shell
make run_3_1
```

### Результат

```
# file: .
# owner: root
# group: adventuretime
# flags: -st
user::rwx
user:finn:rwx
user:jake:rwx
user:bmo:rwx
group::r-x
mask::rwx
other::---
default:user::rwx
default:user:bmo:rwx
default:group::r-x
default:mask::rwx
default:other::---
```

### Вывод

Флаги `-st` показывают SGID и sticky bit. Запись `user:bmo:rwx` действует на каталог, а `default:user:bmo:rwx` задаёт права для новых объектов.

## 3.2. Добавьте в shared_dir файлы от имени нескольких разных персонажей и проверьте — как наследуются права и группа, работает ли защита от удаления чужих файлов.

### Задание

Создать файлы от finn и jake. Проверить `stat` и `getfacl`, записать строку в файл от bmo и попробовать удалить чужие файлы.

### Выполнение

[Код `run_3_2`](./tasks.sh#L80)

```shell
make run_3_2
```

### Результат

```
a -rw-rw---- finn:adventuretime
b -rw-rw---- jake:adventuretime
# file: a
# owner: finn
# group: adventuretime
user::rw-
user:bmo:rwx	#effective:rw-
group::r-x	#effective:r--
mask::rw-
other::---

# file: b
# owner: jake
# group: adventuretime
user::rw-
user:bmo:rwx	#effective:rw-
group::r-x	#effective:r--
mask::rw-
other::---

ACL
rm: cannot remove 'a': Operation not permitted
Отказ, как ожидалось: jake rm -f a
rm: cannot remove 'b': Operation not permitted
Отказ, как ожидалось: bmo rm -f b
```

### Вывод

Оба файла унаследовали группу `adventuretime`. Маска ограничила права bmo до `rw-`. Записать и прочитать строку ACL удалось, удалить чужие файлы — нет.

## 3.3. Используя setfacl, удалите ранее выданные права персонажу из 3.1 и убедитесь что доступ ограничен.

### Задание

Убрать права bmo через `setfacl -x u:bmo,d:u:bmo .` и `setfacl -x u:bmo a b`. Повторить чтение, проверку записи и создание файла.

### Выполнение

[Код `run_3_3`](./tasks.sh#L95)

```shell
make run_3_3
```

### Результат

```
# file: .
# owner: root
# group: adventuretime
# flags: -st
user::rwx
user:finn:rwx
user:jake:rwx
group::r-x
mask::rwx
other::---
default:user::rwx
default:group::r-x
default:mask::r-x
default:other::---

# file: a
# owner: finn
# group: adventuretime
user::rw-
group::r-x
mask::r-x
other::---

ACL
Отказ, как ожидалось: bmo test -w a
touch: cannot touch 'c': Permission denied
Отказ, как ожидалось: bmo touch c
```

### Вывод

Читать строку ACL по-прежнему можно через группу. Запись в `a` и создание `c` теперь запрещены. Для старых файлов понадобилось отдельно удалить их ACL.

## Контрольные вопросы

1. **Учётные данные.** В `/etc/passwd` и `/etc/group` хранятся общедоступные сведения об учётных записях и группах. `/etc/shadow` содержит хеши и сроки действия паролей, доступ обычно имеют root и группа shadow.
2. **Passwd** запрашивает текущий пароль при самостоятельной смене. Администратор может задать другой пароль командой `passwd логин` без знания прежнего.
3. **SGID на каталоге** передаёт его группу новым файлам и подкаталогам. Создаваемые подкаталоги наследуют также SGID. Права определяют запрошенный режим, umask или default ACL.
4. **ACL** позволяет дать поимённый доступ, например `setfacl -m u:bmo:rw file`. Итоговые разрешения именованного пользователя ограничивает маска ACL.
5. **SUID и SGID** у исполняемых файлов меняют эффективный UID или GID. Ошибка в такой программе может дать лишние полномочия. В общем каталоге без sticky bit можно удалить чужие записи при наличии записи и поиска. Следует ограничивать специальные биты и проверять владельцев.
