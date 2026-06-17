# MTProto Proxy

Запуск Telegram MTProto proxy через Docker Compose.

## Установка

На сервере с установленными Docker и Docker Compose выполните:

```sh
make install
```

Команда создаст `.env`, сгенерирует секрет, запустит контейнер и выведет ссылку для подключения. Если публичный IP не определился автоматически, укажите его явно:

```sh
make install HOST=1.2.3.4
```

Для домена:

```sh
make install HOST=proxy.example.com
```

## Команды

```sh
make up              # запустить proxy
make down            # остановить proxy
make restart         # перезапустить proxy
make logs            # смотреть логи
make ps              # статус контейнера
make link HOST=1.2.3.4
make clean           # остановить и удалить volume с данными
```

По умолчанию proxy слушает порт `443`. Чтобы изменить порт:

```sh
make install MTPROTO_PORT=8443 HOST=1.2.3.4
```
