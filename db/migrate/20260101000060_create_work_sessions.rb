class CreateWorkSessions < ActiveRecord::Migration[8.0]
  def change
    create_table :work_sessions do |t|
      t.references :task, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.datetime   :started_at, null: false
      t.datetime   :ended_at
      t.integer    :duration_minutes, default: 0, null: false
      t.text       :notes
      t.timestamps
    end
    add_index :work_sessions, :started_at
  end
end
