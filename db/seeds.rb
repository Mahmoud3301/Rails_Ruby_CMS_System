languages = %w[English Arabic Italian]

languages.each do |name|
  Language.find_or_create_by!(name: name)
end

puts "Languages created successfully!"