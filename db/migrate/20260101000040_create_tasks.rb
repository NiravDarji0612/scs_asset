class CreateTasks < ActiveRecord::Migration[8.0]
  def change
    create_table :tasks do |t|
      t.references :project, null: false, foreign_key: true
      t.references :assignee, foreign_key: { to_table: :users }
      t.references :reporter, foreign_key: { to_table: :users }
      t.string  :title, null: false
      t.text    :description
      t.integer :status, default: 0, null: false
      t.integer :priority, default: 1, null: false
      t.integer :position, default: 0, null: false
      t.string  :labels, default: [], array: true
      t.decimal :estimated_hours, precision: 8, scale: 2, default: 0
      t.decimal :actual_hours,    precision: 8, scale: 2, default: 0
      t.date    :due_date
      t.timestamps
    end
    add_index :tasks, :status
    add_index :tasks, :priority
    add_index :tasks, :due_date
  end
end
