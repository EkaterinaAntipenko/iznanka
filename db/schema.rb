# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_21_090005) do
  create_table "articles", force: :cascade do |t|
    t.integer "brand_id"
    t.string "title", null: false
    t.string "slug", null: false
    t.string "subtitle"
    t.string "topic", null: false
    t.date "published_on", null: false
    t.integer "reading_time"
    t.string "cover"
    t.string "credits"
    t.integer "featured_position"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["brand_id"], name: "index_articles_on_brand_id"
    t.index ["published_on"], name: "index_articles_on_published_on"
    t.index ["slug"], name: "index_articles_on_slug", unique: true
    t.index ["topic"], name: "index_articles_on_topic"
  end

  create_table "brands", force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.string "category"
    t.string "city"
    t.string "founder"
    t.string "aesthetic"
    t.string "logo"
    t.string "cover"
    t.string "website_url"
    t.string "telegram_url"
    t.string "vitrine_url"
    t.string "address"
    t.integer "position", default: 0, null: false
    t.integer "featured_position"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["position"], name: "index_brands_on_position"
    t.index ["slug"], name: "index_brands_on_slug", unique: true
  end

  create_table "item_photos", force: :cascade do |t|
    t.integer "item_id", null: false
    t.string "image", null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["item_id"], name: "index_item_photos_on_item_id"
  end

  create_table "items", force: :cascade do |t|
    t.integer "brand_id", null: false
    t.string "name", null: false
    t.string "slug", null: false
    t.string "category", default: "clothing", null: false
    t.text "details"
    t.string "material"
    t.string "print"
    t.string "pattern"
    t.string "gender"
    t.string "color"
    t.text "story"
    t.string "shop_url"
    t.string "photo"
    t.string "model_photo"
    t.integer "position", default: 0, null: false
    t.integer "calibration_position"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["brand_id", "position"], name: "index_items_on_brand_id_and_position"
    t.index ["brand_id"], name: "index_items_on_brand_id"
    t.index ["slug"], name: "index_items_on_slug", unique: true
  end

  create_table "sections", force: :cascade do |t|
    t.string "sectionable_type", null: false
    t.integer "sectionable_id", null: false
    t.string "title", null: false
    t.string "toc_title"
    t.boolean "show_heading", default: true, null: false
    t.boolean "in_toc", default: true, null: false
    t.text "body"
    t.string "image"
    t.string "caption"
    t.boolean "image_contain", default: false, null: false
    t.boolean "image_mono", default: false, null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["sectionable_type", "sectionable_id"], name: "index_sections_on_sectionable"
  end

  add_foreign_key "articles", "brands"
  add_foreign_key "item_photos", "items"
  add_foreign_key "items", "brands"
end
