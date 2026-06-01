class CreateTimesheets < ActiveRecord::Migration[8.0]
  def change
    create_table :timesheets do |t|
      t.references :user,    null: false, foreign_key: true
      t.references :project, foreign_key: true
      t.references :task,    foreign_key: true
      t.date    :work_date,  null: false
      t.decimal :hours, precision: 6, scale: 2, null: false, default: 0
      t.text    :description
      t.integer :status, default: 0, null: false
      t.references :approver, foreign_key: { to_table: :users }
      t.datetime :approved_at
      t.timestamps
    end
    add_index :timesheets, :work_date
    add_index :timesheets, :status
  end
end
