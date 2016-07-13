class InstrumentsController < ApplicationController
  before_action :set_instrument, only: [:show, :edit, :update, :destroy, :upload]
  before_action :validate_admin_privileges!, only: [:new, :create, :edit, :destroy, :upload, :update]

  # GET /instruments
  # GET /instruments.json
  def index
    @instruments = Instrument.all.order(:id)
  end

  # GET /instruments/1
  # GET /instruments/1.json
  def show
  end

  # GET /instruments/new
  def new
    @instrument = Instrument.new
  end

  # GET /instruments/1/edit
  def edit
  end

  # POST /instruments
  # POST /instruments.json
  def create
    @instrument = Instrument.new(instrument_params)

    respond_to do |format|
      if @instrument.save
        format.html { redirect_to @instrument, notice: 'Instrument was successfully created.' }
        format.json { render :show, status: :created, location: @instrument }
      else
        format.html { render :new }
        format.json { render json: @instrument.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /instruments/1
  # PATCH/PUT /instruments/1.json
  def update
    respond_to do |format|
      if @instrument.update(instrument_params)
        format.html { redirect_to @instrument, notice: 'Instrument was successfully updated.' }
        format.json { render :show, status: :ok, location: @instrument }
      else
        format.html { render :edit }
        format.json { render json: @instrument.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /instruments/1
  # DELETE /instruments/1.json
  def destroy
    @instrument.destroy
    respond_to do |format|
      format.html { redirect_to instruments_url, notice: 'Instrument was successfully destroyed.' }
      format.json { head :no_content }
    end
  end

  def upload
    uploaded_io = params[:csv_file]
    File.open(Rails.root.join('public', 'uploads', uploaded_io.original_filename), 'wb') do |file|
      file.write(uploaded_io.read)
      CSV.foreach(Rails.root.join('public', 'uploads', uploaded_io.original_filename)) do |row|
        Period.new(instrument_id: @instrument.id, quote_date: Chronic.parse(row[0]),
                   quote_time: Chronic.parse(row[1]), open_price: row[2],
                   high_price: row[3], low_price: row[4], close_price: row[5],
                   volume: row[6])
            .save
      end
    end
    Order.predict_all
    Position.predict_all
    redirect_to periods_path, notice: 'Sucessfully uploaded'
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_instrument
      @instrument = Instrument.find(params[:id])
    end

    # Never trust parameters from the scary internet, only allow the white list through.
    def instrument_params
      params.require(:instrument).permit(:name,
                                         :short_name,
                                         :description,
                                         :exchange,
                                         :spread,
                                         :default_date,
                                         :csv_file)
    end
end
