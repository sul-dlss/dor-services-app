# frozen_string_literal: true

require 'socket'

conn = Bunny.new(hostname: Settings.rabbitmq.hostname,
                 vhost: Settings.rabbitmq.vhost,
                 username: Settings.rabbitmq.username,
                 password: Settings.rabbitmq.password,
                 connection_name: "dor-services-app:sneakers (#{Socket.gethostname})")
Sneakers.configure connection: conn
Sneakers.logger.level = Logger::INFO
Sneakers.error_reporters << proc { |exception, _worker, context_hash| Honeybadger.notify(exception, context_hash) }
