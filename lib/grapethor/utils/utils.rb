require 'dry/inflector'
require 'yaml'
require 'date'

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
          sample: 123.45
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

    def param_to_type(param)
      ATTRS_MAP.dig(app_orm.to_sym, param.to_sym, :type) || 'Unknown'
    end

    def sample_value(param, path = false)
      value = ATTRS_MAP.dig(app_orm.to_sym, param.to_sym, :sample) || 'unknown'
      return value.to_s if path

      case value
      when DateTime then "DateTime.parse(#{value.to_s.inspect})"
      when Date then "Date.parse(#{value.to_s.inspect})"
      when Time then "Time.at(#{value.to_i})"
      else value.inspect
      end
    end

    def inflector
      @inflector ||= Dry::Inflector.new
    end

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
        YAML.load(File.read(File.join(app_path, CONFIG_FILENAME)))
      rescue Errno::ENOENT, Errno::EACCES
        say "\n ERROR: Config file not found. Try grapethor command with -p, [--path=PATH] option."
      end
    end


    def test_dirname
      TEST_FRAMEWORK_DIRNAME[app_test_framework.to_sym]
    end

  end
end
