class CreateSections < ActiveRecord::Migration[8.1]
  def change
    # Разделы текста статьи или страницы «О бренде»: пункт оглавления, текст
    # и фото с подписью, привязанное к разделу
    create_table :sections do |t|
      t.references :sectionable, polymorphic: true, null: false
      t.string :title, null: false                         # заголовок в тексте
      t.string :toc_title                                  # пункт оглавления, если отличается
      t.boolean :show_heading, null: false, default: true  # «введение» в тексте без заголовка
      t.boolean :in_toc, null: false, default: true        # «О бренде» в оглавление не попадает
      t.text :body
      t.string :image
      t.string :caption
      t.boolean :image_contain, null: false, default: false  # вписать фото целиком, без обрезки
      t.boolean :image_mono, null: false, default: false     # ч/б, как карта в макете «О бренде»
      t.integer :position, null: false, default: 0

      t.timestamps
    end
  end
end
