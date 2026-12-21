class CreateBrands < ActiveRecord::Migration[8.1]
  def change
    create_table :brands do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.string :category                # «одежда и аксессуары» — пометка в квадратных скобках
      t.string :city                    # «Киров, Россия»
      t.string :founder
      t.string :aesthetic
      t.string :logo
      t.string :cover                   # фото для карточки на главной
      t.string :website_url
      t.string :telegram_url
      t.string :vitrine_url
      t.string :address                 # офлайн-точка, если есть
      t.integer :position, null: false, default: 0
      t.integer :featured_position      # место в ряду брендов на главной, nil — не показывать

      t.timestamps
    end
    add_index :brands, :slug, unique: true
    add_index :brands, :position
  end
end
