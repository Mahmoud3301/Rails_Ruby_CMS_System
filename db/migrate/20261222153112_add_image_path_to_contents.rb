class AddImagePathToContents < ActiveRecord::Migration[8.1]
  def change
    add_column :contents, :image_path, :string
  end
end
