namespace :identity do
  desc "Create the first cooperative owner using BOOTSTRAP_* environment variables"
  task bootstrap_owner: :environment do
    name = ENV.fetch("BOOTSTRAP_COOPERATIVE_NAME")
    slug = ENV.fetch("BOOTSTRAP_COOPERATIVE_SLUG")
    email = ENV.fetch("BOOTSTRAP_OWNER_EMAIL").strip.downcase
    full_name = ENV.fetch("BOOTSTRAP_OWNER_NAME")
    password = ENV.fetch("BOOTSTRAP_OWNER_PASSWORD")

    abort "BOOTSTRAP_OWNER_PASSWORD must be at least 12 characters" if password.length < 12
    abort "Refusing to bootstrap when users already exist" if User.exists?

    Cooperative.transaction do
      cooperative = Cooperative.create!(name: name, slug: slug)
      user = User.create!(email: email, full_name: full_name, password: password, password_confirmation: password)
      Membership.create!(user: user, cooperative: cooperative, role: "owner", status: "active")
    end

    puts "Owner and cooperative created. Remove bootstrap environment variables now."
  end
end
