# frozen_string_literal: true

# With VISUALCI_DIR set, keeps every PDF and screenshot that Grover renders in the
# specs, named after the example, so VisualCI can compare them between commits.
if ENV['VISUALCI_DIR']
  require 'fileutils'

  module VisualCISave
    def convert(method, url_or_html, options)
      result = super
      save_for_visualci(method, result) if result.is_a?(String) && RSpec.current_example
      result
    end

    private

    def save_for_visualci(method, result)
      ext = if result.start_with?('%PDF') then 'pdf'
            elsif result.start_with?("\x89PNG".b) then 'png'
            end
      return unless ext && %i[pdf screenshot].include?(method.to_sym)

      name = RSpec.current_example.full_description.gsub(/[^A-Za-z0-9]+/, '_').gsub(/^_|_$/, '')[0, 150]
      FileUtils.mkdir_p ENV.fetch('VISUALCI_DIR')
      # A retried example starts again at 1, so it overwrites its earlier files.
      n = (RSpec.current_example.metadata[:visualci_count] += 1)
      name = "#{name}_#{n}" if n > 1
      File.binwrite(File.join(ENV.fetch('VISUALCI_DIR'), "#{name}.#{ext}"), result)
    end
  end

  Grover::Processor.prepend VisualCISave
  RSpec.configure { |config| config.before { |example| example.metadata[:visualci_count] = 0 } }
end
