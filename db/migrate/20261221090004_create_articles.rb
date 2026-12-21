class CreateArticles < ActiveRecord::Migration[8.1]
  def change
    create_table :articles do |t|
      t.references :brand, foreign_key: true    # о каком бренде, может не быть
      t.string :title, null: false
      t.string :slug, null: false
      t.string :subtitle                        # подзаголовок на карточке
      t.string :topic, null: false              # material / brand / creation / item
      t.date :published_on, null: false
      t.integer :reading_time                   # минут
      t.string :cover
      t.string :credits                         # «Текст: редакция «Изнанки»»
      t.integer :featured_position              # 1–3 — выделенные статьи на странице статей

      t.timestamps
    end
    add_index :articles, :slug, unique: true
    add_index :articles, :published_on
    add_index :articles, :topic
  end
end
