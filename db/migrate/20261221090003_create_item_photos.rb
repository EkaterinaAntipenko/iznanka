class CreateItemPhotos < ActiveRecord::Migration[8.1]
  def change
    create_table :item_photos do |t|
      t.references :item, null: false, foreign_key: true
      t.string :image, null: false
      t.integer :position, null: false, default: 0

      t.timestamps
    end
  end
end
