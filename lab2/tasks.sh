mkdir -p "$work"
cd "$work"

run_1_1() {
    bash "$root/lab2/create-data.sh"
    cat top_lists/*.txt
}

inode() {
    debugfs -R "stat /$1" lists.ext4 2>/dev/null | awk '/^Inode:/{print $2}'
}

run_1_2() {
    need run_1_1
    # OverlayFS Docker не является устройством ext4. Работаем с собственной ФС.
    mkdir snapshot
    cp -r top_lists snapshot/
    mkfs.ext4 -q -d snapshot -F lists.ext4 16M
    for f in top_lists/*.txt top_lists; do
        number=$(inode "$f")
        echo "$f — inode $number"
        if [[ -d $f ]]; then
            debugfs -R "ls -l <$number>" lists.ext4
        else
            debugfs -R "cat <$number>" lists.ext4
        fi
    done
    echo 'Оба inode описывают метаданные и блоки. Блоки файла содержат данные, каталога — имена и номера inode.'
}

run_1_3() {
    need run_1_2
    number=$(inode top_lists/info.txt)
    rm top_lists/info.txt
    debugfs -w -R 'rm /top_lists/info.txt' lists.ext4
    debugfs -R "stat <$number>" lists.ext4
    debugfs -R "cat <$number>" lists.ext4
    debugfs -R 'ls -l /top_lists' lists.ext4
    [[ -z $(inode top_lists/info.txt) ]]
    echo 'Запись удалена из каталога. Освобождённые блоки могут быть использованы повторно.'
}

run_2_1() {
    need run_1_3
    mkdir archive_lists
    cp top_lists/*.txt archive_lists/
    mv top_lists/films.txt top_lists/films_old.txt
    ls top_lists archive_lists
}

run_2_2() {
    need run_2_1
    mv -f top_lists/music.txt archive_lists/
    ls -l top_lists archive_lists
    current=(top_lists/*.txt)
    archived=(archive_lists/*.txt)
    [[ ${#current[@]} == 2 && ${#archived[@]} == 3 ]]
}

run_2_3() {
    need run_2_2
    ln -s top_lists/books.txt my_books_link
    ln top_lists/books.txt my_books_hardlink
    ls -li my_books* top_lists/books.txt
    cat my_books_link my_books_hardlink
    rm top_lists/books.txt
    [[ -L my_books_link && ! -e my_books_link ]]
    echo 'Символическая ссылка потеряла цель. Жёсткая сохранила inode и содержимое.'
    cat my_books_hardlink
}

run_2_4() {
    need run_2_3
    rm top_lists/films_old.txt
    rmdir top_lists
    mv archive_lists top_lists
    ls -l top_lists
}

run_3_1() {
    cp -r "$root/lab2/my_collection" .
    du -sh my_collection/*
    find my_collection -type f | wc -l
}

run_3_2() {
    dd if=/dev/zero of=collection.img bs=512 count=204800
    mkfs.vfat -F 32 collection.img
    blkid -p collection.img
}

run_3_3() {
    need run_3_1
    need run_3_2
    mkdir new_dir
    echo 'Без loop-устройства используем mtools для записи и чтения непосредственно из FAT32.'
    mcopy -si collection.img my_collection/* ::/
    mdir -i collection.img ::/
    for poem in Foreign/Hamlet.txt Russian/Жираф.txt; do
        mtype -i collection.img "::/poems/$poem" | sed -n '1,5p'
    done
    mcopy -si collection.img '::/*' new_dir/
    diff -qr my_collection new_dir
}

run_3_4() {
    need run_3_3
    tar -C new_dir -cf collection.tar .
    tar -C new_dir -czf collection.tar.gz .
    ls -lh collection.tar*
    mkdir plain compressed
    tar -xf collection.tar -C plain
    tar -xzf collection.tar.gz -C compressed
    diff -qr my_collection plain
    diff -qr my_collection compressed
    echo 'Обе копии совпали с оригиналом. Gzip сжимает повторяющиеся данные, особенно в текстах и BMP.'
}
