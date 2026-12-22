class CreateContents < ActiveRecord::Migration[8.1]
  def change
    create_table :contents do |t|
      t.string :name, null: false
      t.string :name_ar

      t.text :description
      t.text :description_ar

      t.references :language, null: false, foreign_key: true

      t.references :translated,
                   foreign_key: { to_table: :contents }

      t.timestamps
    end
  end
end