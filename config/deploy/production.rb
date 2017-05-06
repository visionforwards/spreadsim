role :web,            'deployer@w03.mconsult.everycity.co.uk', primary: true
role :app,            'deployer@w03.mconsult.everycity.co.uk'
role :db,             'deployer@w03.mconsult.everycity.co.uk'

server 'w03.mconsult.everycity.co.uk', user: 'deployer', roles: %w{web app}

set :deploy_to, "/var/apps/spreadsim"
set :rvm_ruby_version, "ruby-2.3.3@#{fetch(:application)} --create"
set :rails_env, 'production'
set :branch, 'vl-capistrano-new'

set :whenever_identifier, ->{ "#{fetch(:application)}" }
set :whenever_roles, ->{ [:app, :web] }
