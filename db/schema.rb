# encoding: UTF-8
# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# Note that this schema.rb definition is the authoritative source for your
# database schema. If you need to create the application database on another
# system, you should be using db:schema:load, not running all the migrations
# from scratch. The latter is a flawed and unsustainable approach (the more migrations
# you'll amass, the slower it'll run and the greater likelihood for issues).
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema.define(version: 20160527135311) do

  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "instruments", force: :cascade do |t|
    t.string   "name"
    t.string   "short_name"
    t.string   "description"
    t.string   "exchange"
    t.datetime "created_at",   null: false
    t.datetime "updated_at",   null: false
    t.float    "spread"
    t.date     "default_date"
  end

  add_index "instruments", ["exchange"], name: "index_instruments_on_exchange", using: :btree
  add_index "instruments", ["name"], name: "index_instruments_on_name", using: :btree

  create_table "periods", force: :cascade do |t|
    t.integer  "instrument_id"
    t.date     "quote_date"
    t.time     "quote_time"
    t.float    "open_price"
    t.float    "close_price"
    t.float    "low_price"
    t.float    "high_price"
    t.float    "volume"
    t.datetime "created_at",    null: false
    t.datetime "updated_at",    null: false
  end

  add_index "periods", ["instrument_id"], name: "index_periods_on_instrument_id", using: :btree
  add_index "periods", ["quote_date"], name: "index_periods_on_quote_date", using: :btree

  add_foreign_key "periods", "instruments"
end
