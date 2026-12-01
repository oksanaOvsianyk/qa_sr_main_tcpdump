# Самостійна робота. Основний етап: tcpdump у прошивці Linux для ARM

**Дисципліна:** Тестування та контроль якості (QA) вбудованих систем
**Виконала:** Овсяник Оксана, група ІС-33, кафедра ІСТ, КПІ ім. Ігоря Сікорського
**Дата виконання:** 2 грудня 2026
**Середовище:** Ubuntu 26.04.1 LTS (WSL2), користувач `oksana`, хост `DESKTOP-523JC61`
**Стартова прошивка:** [qa_sr_prep_qemu](https://github.com/oksanaOvsianyk/qa_sr_prep_qemu): Linux 4.19.325, BusyBox 1.31.1, GCC 8.3, QEMU `virt`

## Мета

Крос-компілювати libpcap і tcpdump для ARM, додати tcpdump у rootfs BusyBox, запустити прошивку в QEMU і протестувати мережевий трафік (за інструкцією «tcpdump addon – complete guide»).

## Хід роботи

1. Запуск стартової прошивки: ядро працює, `which tcpdump` нічого не знаходить.
2. libpcap (тег `libpcap-1.8.1`): `./configure --host=arm-linux-gnueabihf --with-pcap=linux`, `make` → `libpcap.a` (1.1 МБ).
3. tcpdump (тег `tcpdump-4.9.2`): `./configure --host=arm-linux-gnueabihf --prefix=~/repos/busybox/_install/usr`, `make`, `make install`. Результат: ELF ARM EABI5, NEEDED тільки `libc.so.6` (libpcap статично).
4. Перепакування `rootfs.cpio.gz` (25 → 28 МБ) і запуск у QEMU.
5. Тестування на платі (інтерфейс `lo`):
   - `tcpdump -i lo -c 10`: 10 пакетів ICMP, 0 dropped;
   - `script.sh` (60 с): 118 пакетів, `tcpdump_out.pcap` 13 476 байт (= 24 + 118 × 114), файл читається `tcpdump -r`.

## Знайдені дефекти

| ID | Дефект | Виправлення |
| --- | --- | --- |
| BUG-01 | В інструкції `tcpdump -I lo` → `any: That device doesn't support monitor mode` | `tcpdump -i lo` (мала `i`) |
| BUG-02 | Скрипт з інструкції `timeout -t 60` → `invalid option -- 't'` у BusyBox 1.31 | `timeout 60 …` |
| BUG-03 | Тег `libpcap-1.8.1` в git дає версію `1.9.0-PRE-GIT` | Для релізу брати архів з tcpdump.org |

## Файли

| Файл | Вміст |
| --- | --- |
| `sr_main.log` | Запис сеансу терміналу (`script`): збирання і тестування |
| `qemu_tcpdump_session.txt` | Сеанс на платі: tcpdump, скрипт, читання pcap |
| `scripts/script.sh` | Виправлений скрипт захоплення трафіку |
| `history_sr_main.txt` | Історія команд основного етапу |
