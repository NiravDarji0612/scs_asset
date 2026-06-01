class CreateAttendances < ActiveRecord::Migration[8.0]
  def change
    create_table :attendances do |t|
      t.references :user, null: false, foreign_key: true
      t.date       :work_date, null: false
      t.datetime   :checked_in_at
      t.datetime   :checked_out_at
      t.integer    :work_minutes, default: 0, null: false
      t.integer    :status, default: 0, null: false
      t.text       :notes
      t.references :overridden_by, foreign_key: { to_table: :users }
      t.timestamps
    end
    add_index :attendances, %i[user_id work_date], unique: true
  end
end
