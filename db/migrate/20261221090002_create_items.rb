class CreateItems < ActiveRecord::Migration[8.1]
  def change
    create_table :items do |t|
      t.references :brand, null: false, foreign_key: true
      t.string :name, null: false
      t.string :slug, null: false
      t.string :category, null: false, default: "clothing"
      t.text :details                   # блок «Детали»
      t.string :material                # блок «Материал»
      t.string :print
      t.string :pattern                 # лекала
      t.string :gender
      t.string :color
      t.text :story                     # блок «История»
      t.string :shop_url                # «На сайт бренда» — где купить
      t.string :photo                   # предметная съёмка
      t.string :model_photo             # вещь на модели — показывается при наведении
      t.integer :position, null: false, default: 0
      t.integer :calibration_position   # место в ленте калибровки, nil — не показывать

      t.timestamps
    end
    add_index :items, :slug, unique: true
    add_index :items, [ :brand_id, :position ]
  end
end
