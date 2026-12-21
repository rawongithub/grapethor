require "erb"
require "test_helper"
require "tmpdir"

describe "Generated applications" do
  it "keeps irregular and compound names consistent" do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        capture_subprocess_io do
          Grapethor::CLI.start %w[new example --no-swagger]
          Dir.chdir("example") do
            Grapethor::CLI.start %w[api v1]
            Grapethor::CLI.start %w[resource people -a name:string]
            Grapethor::CLI.start %w[endpoint order_items search]
            assert_includes File.read("app/models/person.rb"), "class Person"
            assert_includes File.read("api/v1/people.rb"), "resource :people"
            assert_includes File.read("api/v1/order_items.rb"), "class OrderItems"
            assert_includes File.read("api/v1/base.rb"), "mount APIv1::People"
          end
        end
      end
    end
  end
end

describe "Database templates" do
  %w[sqlite postgresql mysql].product(%w[minitest rspec], %w[puma thin]).each do |db, framework, server|
    it "configures #{db}, #{framework} and #{server}" do
      Dir.mktmpdir do |dir|
        Dir.chdir(dir) do
          capture_subprocess_io do
            Grapethor::CLI.start %W[new app -d #{db} -t #{framework} -s #{server} --no-swagger]
          end
          services = YAML.safe_load_file("app/docker-compose.yml").fetch("services")
          config = ERB.new(File.read("app/config/database.yml")).result
          adapter = YAML.safe_load(config, aliases: true).dig("development", "adapter")
          assert_equal({ "sqlite" => "sqlite3", "mysql" => "mysql2", "postgresql" => "postgresql" }.fetch(db), adapter)
          assert_equal db != "sqlite", services.key?("db")
          assert_includes File.read("app/Dockerfile"), %("#{server}")
          gemfile = File.read("app/Gemfile")
          [adapter == "postgresql" ? "pg" : adapter, framework, server].each do |gem_name|
            assert_includes gemfile, "gem '#{gem_name}'"
          end
          refute_includes File.read("app/config.ru"), "swagger"
        end
      end
    end
  end
end
