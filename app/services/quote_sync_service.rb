class QuoteSyncService

  RESOLUTION_IN_THE_LINKS = %w(daily 240 60 30 15 5 1)
  # RESOLUTION_IN_THE_LINKS = %w(daily 240 60 30 15 5 1)
  RESOLUTION_IN_THE_SYSTEM = %w(D 240 60 30 15 5 1)
  # RESOLUTION_IN_THE_SYSTEM = %w(D 240 60 30 15 5 1)

  BASE_URL = 'http://s3.eu-central-1.amazonaws.com/spreadsim/quotes/'

  def initialize
    @instruments = YAML.load_file(Rails.root.join('db', 'data', 'instruments.yml'))
  end

  def create_instruments
    @instruments.map { |i|
      Instrument.find_or_create_by(name: i['name']) do |market|
        market.description  = i['description']
        market.spread       = i['spread']
        market.exchange     = i['exchange']
        market.default_date = i['default_date']
      end
    }
  end

  def update_descriptions
    @instruments.map { |i|
      Instrument.find_by(name: i['name']).update_attributes(description: i['description'])
    }
  end

  def update_spread
    @instruments.map { |i|
      Instrument.find_by(name: i['name']).update_attributes(spread: i['spread'])
    }
  end

  def get_links(i)
    RESOLUTION_IN_THE_LINKS.map {|r|
      URI::encode "#{BASE_URL}#{i['exchange']}_#{i['name']}_#{i['description']}_#{r}.txt"
    }
  end

  def get_links_all_instruments
    @instruments.map {|i|
      get_links(i)
    }
  end

  def check_number_of_lines_and_import
    get_links_all_instruments.map.with_index { |i, iindex|
      i.map.with_index { |res, index|
        file = get_file_name(res)
        Rails.logger.info(@instruments[iindex]['name'])
        Rails.logger.info(RESOLUTION_IN_THE_SYSTEM[index])
        if RESOLUTION_IN_THE_SYSTEM[index] == '1'
          insert_periods(@instruments[iindex]['name'], RESOLUTION_IN_THE_SYSTEM[index], file)
        end
        insert_quotes(@instruments[iindex]['name'], RESOLUTION_IN_THE_SYSTEM[index], file)
      }
    }
  end

  def insert_periods(name, resolution, file)
    number_of_lines = `cat "#{file}" | wc -l`.to_i
    instrument = Instrument.find_by_name(name)
    Rails.logger.info("#{number_of_lines} - #{instrument.periods.count}")
    if number_of_lines > 0 && number_of_lines != instrument.periods.count
      Position.joins(period: :instrument).where('instruments.id = ?', instrument.id).delete_all
      Order.joins(period: :instrument).where('instruments.id = ?', instrument.id).delete_all
      instrument.periods.delete_all
      PeriodImportService.new(instrument, file).import
    end
  end

  def insert_quotes(name, resolution, file)
    number_of_lines = `cat "#{file}" | wc -l`.to_i
    instrument = Instrument.find_by_name(name)
    Rails.logger.info("#{number_of_lines} - #{instrument.quotes.where(resolution: resolution).count}")
    if number_of_lines > 0 && number_of_lines != instrument.quotes.where(resolution: resolution).count
      instrument.quotes.where(resolution: resolution).delete_all
      QuoteImportService.new(instrument, resolution, file).import
    end
  end

  def get_file_name(url)
    tmp_file = Tempfile.new('quotes', Rails.root.join('tmp'))
    tmp_file.write(RestClient.get(url))
    tmp_file.rewind
    tmp_file.path
  end
end
