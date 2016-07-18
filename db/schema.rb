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

ActiveRecord::Schema.define(version: 20160718105604) do

  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "active_admin_comments", force: :cascade do |t|
    t.string   "namespace"
    t.text     "body"
    t.string   "resource_id",   null: false
    t.string   "resource_type", null: false
    t.integer  "author_id"
    t.string   "author_type"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "active_admin_comments", ["author_type", "author_id"], name: "index_active_admin_comments_on_author_type_and_author_id", using: :btree
  add_index "active_admin_comments", ["namespace"], name: "index_active_admin_comments_on_namespace", using: :btree
  add_index "active_admin_comments", ["resource_type", "resource_id"], name: "index_active_admin_comments_on_resource_type_and_resource_id", using: :btree

  create_table "admin_users", force: :cascade do |t|
    t.string   "email",                  default: "", null: false
    t.string   "encrypted_password",     default: "", null: false
    t.string   "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer  "sign_in_count",          default: 0,  null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.inet     "current_sign_in_ip"
    t.inet     "last_sign_in_ip"
    t.datetime "created_at",                          null: false
    t.datetime "updated_at",                          null: false
  end

  add_index "admin_users", ["email"], name: "index_admin_users_on_email", unique: true, using: :btree
  add_index "admin_users", ["reset_password_token"], name: "index_admin_users_on_reset_password_token", unique: true, using: :btree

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

  create_table "orders", force: :cascade do |t|
    t.integer  "user_id"
    t.integer  "period_id"
    t.float    "level",              default: 0.0
    t.integer  "amount",             default: 0
    t.datetime "created_at",                         null: false
    t.datetime "updated_at",                         null: false
    t.boolean  "closed",             default: false
    t.integer  "order_direction",    default: 0
    t.integer  "trigger_period_id"
    t.float    "stop_level"
    t.float    "limit_level"
    t.integer  "trading_session_id"
  end

  add_index "orders", ["period_id"], name: "index_orders_on_period_id", using: :btree
  add_index "orders", ["user_id"], name: "index_orders_on_user_id", using: :btree

  create_table "periods", force: :cascade do |t|
    t.integer  "instrument_id"
    t.date     "quote_date"
    t.time     "quote_time"
    t.float    "open_price"
    t.float    "close_price"
    t.float    "low_price"
    t.float    "high_price"
    t.float    "volume"
    t.datetime "created_at",     null: false
    t.datetime "updated_at",     null: false
    t.datetime "quote_datetime"
  end

  add_index "periods", ["instrument_id", "quote_date", "quote_time"], name: "index_periods_on_instrument_id_and_quote_date_and_quote_time", using: :btree
  add_index "periods", ["instrument_id", "quote_datetime"], name: "index_periods_on_instrument_id_and_quote_datetime", using: :btree
  add_index "periods", ["instrument_id"], name: "index_periods_on_instrument_id", using: :btree
  add_index "periods", ["quote_date"], name: "index_periods_on_quote_date", using: :btree
  add_index "periods", ["quote_datetime"], name: "index_periods_on_quote_datetime", using: :btree

  create_table "positions", force: :cascade do |t|
    t.integer  "user_id"
    t.integer  "position_type"
    t.integer  "amount"
    t.integer  "period_id"
    t.datetime "created_at",                                null: false
    t.datetime "updated_at",                                null: false
    t.boolean  "closed",                    default: false
    t.integer  "order_id"
    t.float    "stop_level"
    t.float    "limit_level"
    t.integer  "stop_trigger_position_id"
    t.integer  "limit_trigger_position_id"
    t.float    "gl"
    t.float    "close_price"
    t.datetime "closed_at"
    t.integer  "trading_session_id"
  end

  add_index "positions", ["order_id"], name: "index_positions_on_order_id", using: :btree
  add_index "positions", ["period_id"], name: "index_positions_on_period_id", using: :btree
  add_index "positions", ["user_id"], name: "index_positions_on_user_id", using: :btree

  create_table "quotes", force: :cascade do |t|
    t.integer  "instrument_id"
    t.string   "resolution"
    t.datetime "datetime"
    t.float    "open"
    t.float    "close"
    t.float    "low"
    t.float    "high"
    t.float    "volume"
    t.datetime "created_at",    null: false
    t.datetime "updated_at",    null: false
  end

  add_index "quotes", ["instrument_id", "resolution", "datetime"], name: "index_quotes_on_instrument_id_and_resolution_and_datetime", using: :btree
  add_index "quotes", ["instrument_id"], name: "index_quotes_on_instrument_id", using: :btree

  create_table "trading_sessions", force: :cascade do |t|
    t.integer  "user_id"
    t.integer  "instrument_id"
    t.float    "start_balance"
    t.float    "balance"
    t.datetime "start_period_date"
    t.datetime "last_period_date"
    t.datetime "created_at",        null: false
    t.datetime "updated_at",        null: false
    t.string   "resolution"
    t.text     "state"
  end

  add_index "trading_sessions", ["instrument_id"], name: "index_trading_sessions_on_instrument_id", using: :btree
  add_index "trading_sessions", ["user_id"], name: "index_trading_sessions_on_user_id", using: :btree

  create_table "users", force: :cascade do |t|
    t.string   "email",                  default: "",      null: false
    t.string   "encrypted_password",     default: "",      null: false
    t.string   "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer  "sign_in_count",          default: 0,       null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.inet     "current_sign_in_ip"
    t.inet     "last_sign_in_ip"
    t.datetime "created_at",                               null: false
    t.datetime "updated_at",                               null: false
    t.float    "balance",                default: 10000.0
  end

  add_index "users", ["email"], name: "index_users_on_email", unique: true, using: :btree
  add_index "users", ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true, using: :btree

  add_foreign_key "orders", "periods"
  add_foreign_key "orders", "users"
  add_foreign_key "periods", "instruments"
  add_foreign_key "positions", "orders"
  add_foreign_key "positions", "periods"
  add_foreign_key "positions", "users"
  add_foreign_key "quotes", "instruments"
  add_foreign_key "trading_sessions", "instruments"
  add_foreign_key "trading_sessions", "users"
end
