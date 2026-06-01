require "faker"

puts "Seeding…"

ActiveRecord::Base.transaction do
  eng = Department.find_or_create_by!(name: "Engineering") { |d| d.description = "Builds the product" }
  ops = Department.find_or_create_by!(name: "Operations")
  hr  = Department.find_or_create_by!(name: "People")

  sick   = LeaveType.find_or_create_by!(name: "Sick")   { |t| t.default_balance_days = 10 }
  casual = LeaveType.find_or_create_by!(name: "Casual") { |t| t.default_balance_days = 12 }
  paid   = LeaveType.find_or_create_by!(name: "Paid")   { |t| t.default_balance_days = 18 }
  unpaid = LeaveType.find_or_create_by!(name: "Unpaid") { |t| t.default_balance_days = 0; t.paid = false }

  admin = User.find_or_create_by!(email: "admin@example.com") do |u|
    u.first_name = "Avery"; u.last_name = "Admin"
    u.role = :admin; u.department = ops; u.job_title = "Founder"
    u.password = "password123"
  end

  manager = User.find_or_create_by!(email: "manager@example.com") do |u|
    u.first_name = "Morgan"; u.last_name = "Manager"
    u.role = :manager; u.department = eng; u.job_title = "Engineering Manager"
    u.password = "password123"
  end

  employees = 6.times.map do |i|
    User.find_or_create_by!(email: "employee#{i + 1}@example.com") do |u|
      u.first_name = Faker::Name.first_name
      u.last_name  = Faker::Name.last_name
      u.role       = :employee
      u.department = [eng, ops, hr].sample
      u.job_title  = ["Engineer", "Designer", "Analyst", "Recruiter"].sample
      u.password   = "password123"
    end
  end

  team = ([admin, manager] + employees).uniq
  current_year = Date.current.year
  team.each do |u|
    [sick, casual, paid, unpaid].each { |lt| LeaveBalance.for(u, lt, current_year) }
  end

  [["New Year", Date.new(current_year, 1, 1)],
   ["Independence Day", Date.new(current_year, 7, 4)],
   ["Christmas", Date.new(current_year, 12, 25)]
  ].each { |n, d| Holiday.find_or_create_by!(date: d) { |h| h.name = n } }

  3.times do |i|
    project = Project.find_or_create_by!(name: "Project #{Faker::App.name} #{i + 1}") do |p|
      p.code = "PRJ-#{100 + i}"
      p.description = Faker::Lorem.paragraph(sentence_count: 4)
      p.status = Project.statuses.keys.sample
      p.start_date = Date.current - rand(30..90).days
      p.end_date   = Date.current + rand(30..120).days
      p.owner = manager; p.department = eng
    end

    extra = team.sample(rand(3..5)).reject { |u| project.member_ids.include?(u.id) }
    project.members << extra if extra.any?

    Task::STATUSES.keys.each do |status|
      rand(2..4).times do |idx|
        project.tasks.find_or_create_by!(title: "#{status.to_s.titleize} task #{idx + 1} for #{project.code}") do |t|
          t.description = Faker::Lorem.paragraph
          t.status      = status
          t.priority    = Task.priorities.keys.sample
          t.assignee    = team.sample
          t.reporter    = manager
          t.estimated_hours = rand(2..16)
          t.due_date    = Date.current + rand(-3..21).days
          t.position    = idx
        end
      end
    end
  end

  team.each do |u|
    7.times do |i|
      day = Date.current - i.days
      next if [0, 6].include?(day.wday)
      Attendance.find_or_create_by!(user: u, work_date: day) do |a|
        a.checked_in_at  = Time.zone.parse("#{day} 09:#{rand(15..55)}")
        a.checked_out_at = Time.zone.parse("#{day} 18:#{rand(0..45)}")
      end
    end
  end

  team.each do |u|
    Project.limit(2).each do |p|
      3.times do |i|
        Timesheet.find_or_create_by!(user: u, work_date: Date.current - i.days, project: p, task: p.tasks.sample) do |t|
          t.hours = rand(1..6); t.description = Faker::Lorem.sentence; t.status = :submitted
        end
      end
    end
  end
end

puts "Done. Login: admin@example.com / password123"
