# LinuxMonitoring_2
## Задание 7. Prometheus и Grafana 

Установи и настрой Prometheus и Grafana на виртуальную машину.

Получи доступ к веб-интерфейсам Prometheus и Grafana с локальной машины.

Добавь на дашборд Grafana отображение ЦПУ, доступной оперативной памяти, свободное место и кол-во операций ввода/вывода на жестком диске.

Запусти свой bash-скрипт из Задание 2.

Посмотри на нагрузку жесткого диска (место на диске и операции чтения/записи).

Установи утилиту stress и запусти команду stress -c 2 -i 1 -m 1 --vm-bytes 32M -t 10s

Посмотри на нагрузку жесткого диска, оперативной памяти и ЦПУ.


![alt text](screen/7-1.png)

Установим Prometheus, Grafana и утилиту stress на виртуальную машину с помощью команды sudo ./main.sh

![alt text](screen/7-2.png)

Проброс портов в VirtualBox

![alt text](screen/7-3.png)

![alt text](screen/7-4.png)

Доступ к веб-интерфейсам Prometheus и Grafana с локальной машины получен

![alt text](screen/7-5.png)

Data sources

Name - prometheus

Prometheus server URL - http://localhost:9090

Save & test

![alt text](screen/7-6.png)

"+" New dashboard by adding a visualization

Select data source - prometheus

Metrics browser > Enter a PromQL query

CPU Usage % - 100 - (avg(rate(node_cpu_seconds_total{mode="idle"}[1m])) by (instance) * 100)

Available RAM MB- node_memory_MemAvailable_bytes / (1024*1024)

Free Disk Space GB - node_filesystem_avail_bytes{mountpoint="/"} / (1024*1024*1024)

Disk IO (MB/s) - rate(node_disk_written_bytes_total[1m]) / (1024*1024)

Disk IO (MB/s) - rate(node_disk_read_bytes_total[1m]) / (1024*1024)

Save dashboard

![alt text](screen/7-7.png)

Запуск bash-скрипта из Задание 2.

![alt text](screen/7-8.png)

Запуск команды stress -c 2 -i 1 -m 1 --vm-bytes 32M -t 10s

