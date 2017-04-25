lock '3.8.1'

set :application, "spreadsim_#{fetch(:stage)}"
set :repo_url, 'git@github.com:regsapp/spreadsim.git'

set :use_sudo, false
set :deploy_via, :copy
set :keep_releases, 10

set :rvm_type, :user

set :linked_files, %w{ .env config/database.yml }
set :linked_dirs, %w{
  log
  tmp/pids
  tmp/cache
  tmp/sockets
  vendor/bundle
  public/.well-known
}

set :puma_init_active_record, true
set :ssh_options, { forward_agent: true }

namespace :deploy do
  desc 'Setup configs'
  task :setup do
    on roles(:all) do
      execute("mkdir -p #{deploy_to}/shared/config/")
      upload!(".env.production", "#{deploy_to}/shared/.env")
      upload!("config/database.yml", "#{deploy_to}/shared/config/database.yml")
    end
  end
end