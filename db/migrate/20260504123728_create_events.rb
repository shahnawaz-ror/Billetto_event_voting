class CreateEvents < ActiveRecord::Migration[8.0]
  def change
    create_table :events do |t|
      t.string :title
      t.datetime :date
      t.string :image
      t.text :description
      t.string :external_id

      t.timestamps
    end
  end
end
