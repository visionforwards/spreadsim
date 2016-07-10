class KibotDataDownloadService
  require 'awesome_print'
  require 'faraday'

  def initialize
    @base_url = 'http://api.kibot.com'
    @resolutions = %w(daily 240 60 30 15 5 1)
    @instruments = [
        {name: 'AUDCAD', description: 'AUSTRALIA, DOLLARS - CANADA, DOLLARS', exchange: 'FX', type: 'Forex'},
        {name: 'AUDCHF', description: 'AUSTRALIA, DOLLARS - SWITZERLAND, FRANCS', exchange: 'FX', type: 'Forex'},
        {name: 'AUDJPY', description: 'AUSTRALIA, DOLLARS - JAPAN, YEN', exchange: 'FX', type: 'Forex'},
        {name: 'AUDNZD', description: 'AUSTRALIA, DOLLARS - NEW ZEALAND, DOLLARS', exchange: 'FX', type: 'Forex'},
        {name: 'AUDUSD', description: 'AUSTRALIA, DOLLARS - UNITED STATES OF AMERICA, DOLLARS', exchange: 'FX', type: 'Forex'},
        {name: 'CADJPY', description: 'CANADA, DOLLARS - JAPAN, YEN', exchange: 'FX', type: 'Forex'},
        {name: 'CHFJPY', description: 'SWITZERLAND, FRANCS - JAPAN, YEN', exchange: 'FX', type: 'Forex'},
        {name: 'EURAUD', description: 'EURO MEMBER COUNTRIES, EURO - AUSTRALIA, DOLLARS', exchange: 'FX', type: 'Forex'},
        {name: 'EURCAD', description: 'EURO MEMBER COUNTRIES, EURO - CANADA, DOLLARS', exchange: 'FX', type: 'Forex'},
        {name: 'EURCHF', description: 'EURO MEMBER COUNTRIES, EURO - SWITZERLAND, FRANCS', exchange: 'FX', type: 'Forex'},
        {name: 'EURGBP', description: 'EURO MEMBER COUNTRIES, EURO - UNITED KINGDOM, POUNDS', exchange: 'FX', type: 'Forex'},
        {name: 'EURJPY', description: 'EURO MEMBER COUNTRIES, EURO - JAPAN, YEN', exchange: 'FX', type: 'Forex'},
        {name: 'EURNZD', description: 'EURO MEMBER COUNTRIES, EURO - NEW ZEALAND, DOLLARS', exchange: 'FX', type: 'Forex'},
        {name: 'EURUSD', description: 'EURO MEMBER COUNTRIES, EURO - UNITED STATES OF AMERICA, DOLLARS', exchange: 'FX', type: 'Forex'},
        {name: 'GBPAUD', description: 'UNITED KINGDOM, POUNDS - AUSTRALIA, DOLLARS', exchange: 'FX', type: 'Forex'},
        {name: 'GBPCHF', description: 'UNITED KINGDOM, POUNDS - SWITZERLAND, FRANCS', exchange: 'FX', type: 'Forex'},
        {name: 'GBPJPY', description: 'UNITED KINGDOM, POUNDS - JAPAN, YEN', exchange: 'FX', type: 'Forex'},
        {name: 'GBPUSD', description: 'UNITED KINGDOM, POUNDS - UNITED STATES OF AMERICA, DOLLARS', exchange: 'FX', type: 'Forex'},
        {name: 'NZDJPY', description: 'NEW ZEALAND, DOLLARS - JAPAN, YEN', exchange: 'FX', type: 'Forex'},
        {name: 'NZDUSD', description: 'NEW ZEALAND, DOLLARS - UNITED STATES OF AMERICA, DOLLARS', exchange: 'FX', type: 'Forex'},
        {name: 'USDCAD', description: 'UNITED STATES OF AMERICA, DOLLARS - CANADA, DOLLARS', exchange: 'FX', type: 'Forex'},
        {name: 'USDCHF', description: 'UNITED STATES OF AMERICA, DOLLARS - SWITZERLAND, FRANCS', exchange: 'FX', type: 'Forex'},
        {name: 'USDJPY', description: 'UNITED STATES OF AMERICA, DOLLARS - JAPAN, YEN', exchange: 'FX', type: 'Forex'},
        {name: 'SPY', description: 'SPDR S&P 500', exchange: 'ETF', type: 'ETF'},
        {name: 'IWM', description: 'iShares Russell 2000 Index', exchange: 'ETF', type: 'ETF'},
        {name: 'QQQ', description: 'PowerShares QQQ', exchange: 'ETF', type: 'ETF'},
        {name: 'EEM', description: 'iShares MSCI Emerging Markets Index', exchange: 'ETF', type: 'ETF'},
        {name: 'GLD', description: 'SPDR Gold Shares', exchange: 'ETF', type: 'ETF'},
        {name: 'TNA', description: 'Direxion Daily Small Cap Bull 3X Shares', exchange: 'ETF', type: 'ETF'},
        {name: 'EFA', description: 'iShares MSCI EAFE Index', exchange: 'ETF', type: 'ETF'},
        {name: 'FAS', description: 'Direxion Daily Financial Bull 3X Shares', exchange: 'ETF', type: 'ETF'},
        {name: 'XLE', description: 'Energy Select Sector SPDR', exchange: 'ETF', type: 'ETF'},
        {name: 'XLF', description: 'Financial Select Sector SPDR', exchange: 'ETF', type: 'ETF'},
        {name: 'EWZ', description: 'iShares MSCI Brazil Index', exchange: 'ETF', type: 'ETF'},
        {name: 'TLT', description: 'iShares Barclays 20 Year Treas Bond', exchange: 'ETF', type: 'ETF'},
        {name: 'VWO', description: 'Vanguard MSCI Emerging Markets ETF', exchange: 'ETF', type: 'ETF'},
        {name: 'DIA', description: 'SPDR Dow Jones Industrial Average', exchange: 'ETF', type: 'ETF'},
        {name: 'FXI', description: 'iShares FTSE China 25 Index Fund', exchange: 'ETF', type: 'ETF'},
        {name: 'GDX', description: 'Market Vectors Gold Miners ETF', exchange: 'ETF', type: 'ETF'},
        {name: 'SSO', description: 'ProShares Ultra S&P500', exchange: 'ETF', type: 'ETF'},
        {name: 'SLV', description: 'iShares Silver Trust', exchange: 'ETF', type: 'ETF'},
        {name: 'XLI', description: 'Industrial Select Sector SPDR', exchange: 'ETF', type: 'ETF'},
        {name: 'FAZ', description: 'Direxion Daily Financial Bear 3X Shares', exchange: 'ETF', type: 'ETF'},
        {name: 'MDY', description: 'SPDR S&P MidCap 400', exchange: 'ETF', type: 'ETF'},
        {name: 'IVV', description: 'iShares S&P 500 Index', exchange: 'ETF', type: 'ETF'},
        {name: 'TZA', description: 'Direxion Daily Small Cap Bear 3X Shares', exchange: 'ETF', type: 'ETF'},
        {name: 'VXX', description: 'iPath S&P 500 VIX Short-Term Futures ETN', exchange: 'ETF', type: 'ETF'},
        {name: 'USO', description: 'United States Oil', exchange: 'ETF', type: 'ETF'},
        {name: 'XLB', description: 'Materials Select Sector SPDR', exchange: 'ETF', type: 'ETF'},
        {name: 'XRT', description: 'SPDR S&P Retail', exchange: 'ETF', type: 'ETF'},
        {name: 'SDS', description: 'ProShares UltraShort S&P500', exchange: 'ETF', type: 'ETF'},
        {name: 'IYR', description: 'iShares Dow Jones US Real Estate', exchange: 'ETF', type: 'ETF'},
        {name: 'QLD', description: 'ProShares Ultra QQQ', exchange: 'ETF', type: 'ETF'},
        {name: 'XOP', description: 'SPDR S&P Oil & Gas Exploration & Prod', exchange: 'ETF', type: 'ETF'},
        {name: 'XLK', description: 'Technology Select Sector SPDR', exchange: 'ETF', type: 'ETF'},
        {name: 'XLU', description: 'Utilities Select Sector SPDR', exchange: 'ETF', type: 'ETF'},
        {name: 'XLV', description: 'Health Care Select Sector SPDR', exchange: 'ETF', type: 'ETF'},
        {name: 'UPRO', description: 'ProShares UltraPro S&P500', exchange: 'ETF', type: 'ETF'},
        {name: 'OIH', description: 'Market Vectors Oil Services ETF', exchange: 'ETF', type: 'ETF'},
        {name: 'XLP', description: 'Consumer Staples Select Sector SPDR', exchange: 'ETF', type: 'ETF'},
        {name: 'HYG', description: 'iShares iBoxx $ High Yield Corporate Bd', exchange: 'ETF', type: 'ETF'},
        {name: 'XLY', description: 'Consumer Discret Select Sector SPDR', exchange: 'ETF', type: 'ETF'},
        {name: 'FXE', description: 'CurrencyShares Euro Trust', exchange: 'ETF', type: 'ETF'},
        {name: 'XME', description: 'SPDR S&P Metals & Mining', exchange: 'ETF', type: 'ETF'},
        {name: 'JNK', description: 'SPDR Barclays Capital High Yield Bond', exchange: 'ETF', type: 'ETF'},
        {name: 'LQD', description: 'iShares iBoxx $ Invest Grade Corp Bond', exchange: 'ETF', type: 'ETF'},
        {name: 'IWF', description: 'iShares Russell 1000 Growth Index', exchange: 'ETF', type: 'ETF'},
        {name: 'ERX', description: 'Direxion Daily Energy Bull 3X Shares', exchange: 'ETF', type: 'ETF'},
        {name: 'SHY', description: 'iShares Barclays 1-3 Year Treasury Bond', exchange: 'ETF', type: 'ETF'},
        {name: 'IWO', description: 'iShares Russell 2000 Growth Index', exchange: 'ETF', type: 'ETF'},
        {name: 'SH', description: 'ProShares Short S&P500', exchange: 'ETF', type: 'ETF'},
        {name: 'VTI', description: 'Vanguard Total Stock Market ETF', exchange: 'ETF', type: 'ETF'},
        {name: 'RSX', description: 'Market Vectors Russia ETF', exchange: 'ETF', type: 'ETF'},
        {name: 'AA', description: 'ALCOA INC., Aluminum', exchange: 'NYSE'},
        {name: 'AAPL', description: 'APPLE INC., Electronic Equipment', exchange: 'NASDAQ'},
        {name: 'ABBV', description: 'ABBVIE INC., Drug Manufacturers - Major', exchange: 'NYSE'},
        {name: 'ABT', description: 'ABBOTT LABORATORIES, Drugs - Generic', exchange: 'NYSE'},
        {name: 'ACN', description: 'ACCENTURE PLC, Information Technology Services', exchange: 'NYSE'},
        {name: 'ACT', description: 'ACTAVIS PLC, Drugs - Generic', exchange: 'NYSE'},
        {name: 'AEP', description: 'AMERICAN ELECTRIC POWER CO., INC., Electric Utilities', exchange: 'NYSE'},
        {name: 'AES', description: 'THE AES CORPORATION, Electric Utilities', exchange: 'NYSE'},
        {name: 'AIG', description: 'AMERICAN INTERNATIONAL GROUP, INC., Property & Casualty Insurance', exchange: 'NYSE'},
        {name: 'ALL', description: 'THE ALLSTATE CORPORATION, Property & Casualty Insurance', exchange: 'NYSE'},
        {name: 'AMGN', description: 'AMGEN INC., Biotechnology', exchange: 'NASDAQ'},
        {name: 'AMZN', description: 'AMAZON.COM INC., Catalog & Mail Order Houses', exchange: 'NASDAQ'},
        {name: 'APA', description: 'APACHE CORP., Independent Oil & Gas', exchange: 'NYSE'},
        {name: 'APC', description: 'ANADARKO PETROLEUM CORPORATION, Independent Oil & Gas', exchange: 'NYSE'},
        {name: 'ATI', description: 'ALLEGHENY TECHNOLOGIES INC., Metal Fabrication', exchange: 'NYSE'},
        {name: 'AVP', description: 'AVON PRODUCTS INC., Personal Products', exchange: 'NYSE'},
        {name: 'AXP', description: 'AMERICAN EXPRESS COMPANY, Credit Services', exchange: 'NYSE'},
        {name: 'BA', description: 'THE BOEING COMPANY, Aerospace-Defense Products & Services', exchange: 'NYSE'},
        {name: 'BAC', description: 'BANK OF AMERICA CORPORATION, Money Center Banks', exchange: 'NYSE'},
        {name: 'BAX', description: 'BAXTER INTERNATIONAL INC., Medical Instruments & Supplies', exchange: 'NYSE'},
        {name: 'BHI', description: 'BAKER HUGHES INCORPORATED, Oil & Gas Equipment & Services', exchange: 'NYSE'},
        {name: 'BIIB', description: 'BIOGEN IDEC INC., Biotechnology', exchange: 'NASDAQ'},
        {name: 'BK', description: 'THE BANK OF NEW YORK MELLON CORPORATION, Asset Management', exchange: 'NYSE'},
        {name: 'BMY', description: 'BRISTOL-MYERS SQUIBB COMPANY, Drug Manufacturers - Major', exchange: 'NYSE'},
        {name: 'BRK.B', description: 'BERKSHIRE HATHAWAY INC., Property & Casualty Insurance', exchange: 'NYSE'},
        {name: 'BUD', description: 'ANHEUSER-BUSCH INBEV SA-NV, Beverages - Brewers', exchange: 'NYSE'},
        {name: 'C', description: 'CITIGROUP INC., Money Center Banks', exchange: 'NYSE'},
        {name: 'CAT', description: 'CATERPILLAR INC., Farm & Construction Machinery', exchange: 'NYSE'},
        {name: 'CBS', description: 'CBS CORPORATION, Entertainment - Diversified', exchange: 'NYSE'},
        {name: 'CCU', description: 'COMPANIA CERVECERIAS UNIDAS S.A., Beverages - Brewers', exchange: 'NYSE'},
        {name: 'CL', description: 'COLGATE-PALMOLIVE CO., Personal Products', exchange: 'NYSE'},
        {name: 'CMCSA', description: 'COMCAST CORPORATION, Entertainment - Diversified', exchange: 'NASDAQ'},
        {name: 'COF', description: 'CAPITAL ONE FINANCIAL CORPORATION, Credit Services', exchange: 'NYSE'},
        {name: 'COP', description: 'CONOCOPHILLIPS, Independent Oil & Gas', exchange: 'NYSE'},
        {name: 'COST', description: 'COSTCO WHOLESALE CORPORATION, Discount, Variety Stores', exchange: 'NASDAQ'},
        {name: 'CPB', description: 'CAMPBELL SOUP COMPANY, Processed & Packaged Goods', exchange: 'NYSE'},
        {name: 'CSCO', description: 'CISCO SYSTEMS, INC., Networking & Communication Devices', exchange: 'NASDAQ'},
        {name: 'CVS', description: 'CVS HEALTH CORPORATION, Health Care Plans', exchange: 'NYSE'},
        {name: 'CVX', description: 'CHEVRON CORPORATION, Major Integrated Oil & Gas', exchange: 'NYSE'},
        {name: 'DD', description: 'E. I. DU PONT DE NEMOURS AND COMPANY, Agricultural Chemicals', exchange: 'NYSE'},
        {name: 'DIS', description: 'THE WALT DISNEY COMPANY, Entertainment - Diversified', exchange: 'NYSE'},
        {name: 'DOW', description: 'THE DOW CHEMICAL COMPANY, Chemicals - Major Diversified', exchange: 'NYSE'},
        {name: 'DVN', description: 'DEVON ENERGY CORPORATION, Independent Oil & Gas', exchange: 'NYSE'},
        {name: 'EBAY', description: 'EBAY INC., Specialty Retail, Other', exchange: 'NASDAQ'},
        {name: 'EMC', description: 'EMC CORPORATION, Data Storage Devices', exchange: 'NYSE'},
        {name: 'EMR', description: 'EMERSON ELECTRIC CO., Industrial Electrical Equipment', exchange: 'NYSE'},
        {name: 'ETR', description: 'ENTERGY CORPORATION, Electric Utilities', exchange: 'NYSE'},
        {name: 'EXC', description: 'EXELON CORPORATION, Diversified Utilities', exchange: 'NYSE'},
        {name: 'F', description: 'FORD MOTOR CO., Auto Manufacturers - Major', exchange: 'NYSE'},
        {name: 'FB', description: 'FACEBOOK, INC., Internet Information Providers', exchange: 'NASDAQ'},
        {name: 'FCX', description: 'FREEPORT-MCMORAN INC., Copper', exchange: 'NYSE'},
        {name: 'FDX', description: 'FEDEX CORPORATION, Air Delivery & Freight Services', exchange: 'NYSE'},
        {name: 'FOXA', description: 'TWENTY-FIRST CENTURY FOX, INC., Entertainment - Diversified', exchange: 'NASDAQ'},
        {name: 'GD', description: 'GENERAL DYNAMICS CORPORATION, Aerospace-Defense Products & Services', exchange: 'NYSE'},
        {name: 'GE', description: 'GENERAL ELECTRIC COMPANY, Diversified Machinery', exchange: 'NYSE'},
        {name: 'GILD', description: 'GILEAD SCIENCES INC., Biotechnology', exchange: 'NASDAQ'},
        {name: 'GM', description: 'GENERAL MOTORS COMPANY, Auto Manufacturers - Major', exchange: 'NYSE'},
        {name: 'GOOG', description: 'GOOGLE INC., Internet Information Providers', exchange: 'NASDAQ'},
        {name: 'GOOGL', description: 'GOOGLE INC., Internet Information Providers', exchange: 'NASDAQ'},
        {name: 'GS', description: 'THE GOLDMAN SACHS GROUP, INC., Investment Brokerage - National', exchange: 'NYSE'},
        {name: 'HAL', description: 'HALLIBURTON COMPANY, Oil & Gas Equipment & Services', exchange: 'NYSE'},
        {name: 'HD', description: 'THE HOME DEPOT, INC., Home Improvement Stores', exchange: 'NYSE'},
        {name: 'HON', description: 'HONEYWELL INTERNATIONAL INC., Diversified Machinery', exchange: 'NYSE'},
        {name: 'HPQ', description: 'HEWLETT-PACKARD COMPANY, Diversified Computer Systems', exchange: 'NYSE'},
        {name: 'IBM', description: 'INTERNATIONAL BUSINESS MACHINES CORPORATION, Information Technology Services', exchange: 'NYSE'},
        {name: 'INTC', description: 'INTEL CORPORATION, Semiconductor - Broad Line', exchange: 'NASDAQ'},
        {name: 'JNJ', description: 'JOHNSON & JOHNSON, Drug Manufacturers - Major', exchange: 'NYSE'},
        {name: 'JPM', description: 'JPMORGAN CHASE & CO., Money Center Banks', exchange: 'NYSE'},
        {name: 'KMI', description: 'KINDER MORGAN, INC., Oil & Gas Pipelines', exchange: 'NYSE'},
        {name: 'KO', description: 'THE COCA-COLA COMPANY, Beverages - Soft Drinks', exchange: 'NYSE'},
        {name: 'LLY', description: 'ELI LILLY AND COMPANY, Drug Manufacturers - Major', exchange: 'NYSE'},
        {name: 'LMT', description: 'LOCKHEED MARTIN CORPORATION, Aerospace-Defense Products & Services', exchange: 'NYSE'},
        {name: 'LOW', description: "LOWE'S COMPANIES INC., Home Improvement Stores", exchange: 'NYSE'},
        {name: 'MA', description: 'MASTERCARD INCORPORATED, Credit Services', exchange: 'NYSE'},
        {name: 'MCD', description: "MCDONALD'S CORP., Restaurants", exchange: 'NYSE'},
        {name: 'MDLZ', description: 'MONDELEZ INTERNATIONAL, INC., Confectioners', exchange: 'NASDAQ'},
        {name: 'MDT', description: 'MEDTRONIC, INC., Medical Appliances & Equipment', exchange: 'NYSE'},
        {name: 'MET', description: 'METLIFE, INC., Life Insurance', exchange: 'NYSE'},
        {name: 'MMM', description: '3M COMPANY, Diversified Machinery', exchange: 'NYSE'},
        {name: 'MO', description: 'ALTRIA GROUP INC., Cigarettes', exchange: 'NYSE'},
        {name: 'MON', description: 'MONSANTO COMPANY, Agricultural Chemicals', exchange: 'NYSE'},
        {name: 'MRK', description: 'MERCK & CO. INC., Drug Manufacturers - Major', exchange: 'NYSE'},
        {name: 'MS', description: 'MORGAN STANLEY, Investment Brokerage - National', exchange: 'NYSE'},
        {name: 'MSFT', description: 'MICROSOFT CORPORATION, Business Software & Services', exchange: 'NASDAQ'},
        {name: 'NKE', description: 'NIKE, INC., Textile - Apparel Footwear & Accessories', exchange: 'NYSE'},
        {name: 'NOV', description: 'NATIONAL OILWELL VARCO, INC., Oil & Gas Equipment & Services', exchange: 'NYSE'},
        {name: 'NSC', description: 'NORFOLK SOUTHERN CORPORATION, Railroads', exchange: 'NYSE'},
        {name: 'NWSA', description: 'NEWS CORPORATION, Broadcasting - TV', exchange: 'NASDAQ'},
        {name: 'ORCL', description: 'ORACLE CORPORATION, Application Software', exchange: 'NYSE'},
        {name: 'OXY', description: 'OCCIDENTAL PETROLEUM CORPORATION, Independent Oil & Gas', exchange: 'NYSE'},
        {name: 'PEP', description: 'PEPSICO, INC., Beverages - Soft Drinks', exchange: 'NYSE'},
        {name: 'PFE', description: 'PFIZER INC., Drug Manufacturers - Major', exchange: 'NYSE'},
        {name: 'PG', description: 'THE PROCTER & GAMBLE COMPANY, Personal Products', exchange: 'NYSE'},
        {name: 'PM', description: 'PHILIP MORRIS INTERNATIONAL, INC., Cigarettes', exchange: 'NYSE'},
        {name: 'QCOM', description: 'QUALCOMM INCORPORATED, Communication Equipment', exchange: 'NASDAQ'},
        {name: 'RF', description: 'REGIONS FINANCIAL CORPORATION, Regional - Southeast Banks', exchange: 'NYSE'},
        {name: 'RTN', description: 'RAYTHEON COMPANY, Aerospace-Defense Products & Services', exchange: 'NYSE'},
        {name: 'S', description: 'SPRINT CORPORATION, Wireless Communications', exchange: 'NYSE'},
        {name: 'SBUX', description: 'STARBUCKS CORPORATION, Specialty Eateries', exchange: 'NASDAQ'},
        {name: 'SLB', description: 'SCHLUMBERGER LIMITED, Oil & Gas Equipment & Services', exchange: 'NYSE'},
        {name: 'SO', description: 'SOUTHERN COMPANY, Electric Utilities', exchange: 'NYSE'},
        {name: 'SPG', description: 'SIMON PROPERTY GROUP INC., REIT - Retail', exchange: 'NYSE'},
        {name: 'T', description: 'AT&T, INC., Telecom Services - Domestic', exchange: 'NYSE'},
        {name: 'TGT', description: 'TARGET CORP., Discount, Variety Stores', exchange: 'NYSE'},
        {name: 'TWX', description: 'TIME WARNER INC., Entertainment - Diversified', exchange: 'NYSE'},
        {name: 'TXN', description: 'TEXAS INSTRUMENTS INC., Semiconductor - Broad Line', exchange: 'NASDAQ'},
        {name: 'UNH', description: 'UNITEDHEALTH GROUP INCORPORATED, Health Care Plans', exchange: 'NYSE'},
        {name: 'UNP', description: 'UNION PACIFIC CORPORATION, Railroads', exchange: 'NYSE'},
        {name: 'UPS', description: 'UNITED PARCEL SERVICE, INC., Air Delivery & Freight Services', exchange: 'NYSE'},
        {name: 'USB', description: 'U.S. BANCORP, Regional - Midwest Banks', exchange: 'NYSE'},
        {name: 'UTX', description: 'UNITED TECHNOLOGIES CORPORATION, Aerospace-Defense Products & Services', exchange: 'NYSE'},
        {name: 'V', description: 'VISA INC., Credit Services', exchange: 'NYSE'},
        {name: 'VZ', description: 'VERIZON COMMUNICATIONS INC., Telecom Services - Domestic', exchange: 'NYSE'},
        {name: 'WFC', description: 'WELLS FARGO & COMPANY, Money Center Banks', exchange: 'NYSE'},
        {name: 'WMB', description: 'WILLIAMS COMPANIES, INC., Oil & Gas Pipelines', exchange: 'NYSE'},
        {name: 'WMT', description: 'WAL-MART STORES INC., Discount, Variety Stores', exchange: 'NYSE'},
        {name: 'WY', description: 'WEYERHAEUSER CO., Lumber, Wood Production', exchange: 'NYSE'},
        {name: 'XOM', description: 'EXXON MOBIL CORPORATION, Major Integrated Oil & Gas', exchange: 'NYSE'},
        {name: 'XRX', description: 'XEROX CORPORATION, Information Technology Services', exchange: 'NYSE'}
    ]

    @conn = Faraday.new(url: @base_url) do |faraday|
      faraday.request  :url_encoded             # form-encode POST params
      faraday.response :logger                  # log requests to STDOUT
      faraday.adapter  Faraday.default_adapter  # make requests with Net::HTTP
    end
  end

  def login
    response = @conn.get do |req|
      req.params['action'] = 'login'
      req.params['user'] = ARGV[0]
      req.params['password'] = ARGV[1]
    end
    ap response
  end

  def get_instrument(name, description, exchange, interval, startdate, type)
    if File.file?("tmp/#{exchange}_#{name}_#{description}_#{interval}.txt")
      ap 'Skipping'
      return
    end
    response = @conn.get do |req|
      req.params['action'] = 'history'
      req.params['symbol'] = name
      req.params['interval'] = interval
      req.params['startdate'] = startdate
      req.params['attach'] = 1
      if type
        req.params['type'] = type
      end
    end
    File.open("tmp/#{exchange}_#{name}_#{description}_#{interval}.txt", 'wb') { |fp| fp.write(response.body) }
  end

  def get_all_instruments(startdate)
    @instruments.each do |instrument|
      ap instrument
      @resolutions.each do |interval|
        get_instrument(instrument[:name], instrument[:description], instrument[:exchange], interval, startdate,
                       instrument[:type])
      end
    end
  end
end

@service = KibotDataDownloadService.new
@service.login
@service.get_all_instruments('1/1/2014')
