class AddUniqueIndexToContentsTranslations < ActiveRecord::Migration[8.1]
  def change
    add_index :contents,
              [:translated_id, :language_id],
              unique: true,
              name: "index_unique_content_translations"
  end
end
