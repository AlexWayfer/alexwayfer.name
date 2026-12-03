# frozen_string_literal: true

require 'date'
require 'fileutils'
require 'open3'
require 'yaml'

RSpec.describe 'Compilation PDF' do
	subject(:compile) do
		FileUtils.mkdir_p(File.dirname(pdf_path))
		system(
			{
				'FERRUM_DEFAULT_TIMEOUT' => '30',
				'FERRUM_PROCESS_TIMEOUT' => '30'
			},
			'exe/compile.rb pdf'
		)
	end

	let(:root) { "#{__dir__}/../.." }

	let(:pdf_path) do
		profile = YAML.load_file(
			"#{root}/config/profile.yaml",
			permitted_classes: [Date]
		)
		first_name = profile.fetch('first_name')
		last_name = profile.fetch('last_name')

		"#{root}/compiled/#{first_name} #{last_name}.pdf"
	end

	it { is_expected.to be true }

	describe 'text' do
		subject do
			text, status = Open3.capture2('pdftotext', '-layout', pdf_path, '-')
			raise "pdftotext failed: #{status}" unless status.success?

			text.gsub(/\s+/, ' ').strip
		end

		let(:header) do
			date = Date.today.strftime('%B %-d, %Y')
			"This is a snapshot of the alexwayfer.name dated #{date}."
		end

		before do
			compile
		end

		it { is_expected.to include header }

		it { is_expected.to include 'Alexander (Aleksandr) Popov' }
	end
end
