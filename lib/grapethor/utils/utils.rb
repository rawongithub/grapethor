require 'bigdecimal'
require 'date'
require 'yaml'

module Grapethor
  module Utils

    CONFIG_FILENAME = '.grapethor.yml'

    ATTRS_MAP = {
      activerecord: {
        bigint: {
          type: 'Integer',
          sample: 123456789
        },
        # binary: {
        #   type: '',
        #   sample:
        # },
        boolean: {
          type: 'Boolean',
          sample: true
        },
        date: {
          type: 'Date',
          sample: Date.today
        },
        datetime: {
          type: 'DateTime',
          sample: DateTime.now
        },
        decimal: {
          type: 'BigDecimal',
          sample: BigDecimal(123.45, 2)
        },
        float: {
          type: 'Float',
          sample: 123.45
        },
        integer: {
          type: 'Integer',
          sample: 123
        },
        numeric: {
          type: 'Numeric',
          sample: 123
        },
        string: {
          type: 'String',
          sample: 'MyString'
        },
        text: {
          type: 'String',
          sample: "MyText"
        },
        time: {
          type: 'Time',
          sample: Time.now
        }
      }
    }


    TEST_FRAMEWORK_DIRNAME = {
      minitest: 'test',
      rspec: 'spec'
    }


    private

    def alert(msg, color='red')
      say "\n#{msg}\n\n", color.to_sym
    end


    def report(msg)
      arguments = self.class.arguments.inject({}) { |args, a| args.merge!(a.name => instance_eval(a.name)) }
      say <<~MSG

        #{msg}
        arguments: #{arguments}
        options: #{options}

      MSG
      yield
      say "\nWell done!"
    end


    def config_filename(app_path)
      begin
        config = YAML.safe_load(File.read(File.join(app_path, CONFIG_FILENAME)))
        raise Thor::Error, 'Invalid configuration: expected a mapping' unless config.is_a?(Hash)
        config
      rescue Errno::ENOENT, Errno::EACCES
        raise Thor::Error, "Config file not found or unreadable. Use --path=PATH."
      rescue Psych::Exception => e
        raise Thor::Error, "Invalid YAML configuration: #{e.message}"
      end
    end


    def test_dirname
      TEST_FRAMEWORK_DIRNAME[app_test_framework.to_sym]
    end

  end
end
