# Rails Ruby CMS System

<p align="center">
  <img src="repo_rails.png" alt="Rails Ruby CMS System" width="100%">
</p>

A Content Management System built with **Ruby on Rails**, designed to manage multilingual content through a clean, organized, and maintainable architecture.

## Overview

Rails Ruby CMS is a web-based application that allows users to create, manage, edit, and organize content in multiple languages.

The system supports Arabic as the primary content language, with the ability to create English and Italian translations linked to their original Arabic content.

The project focuses on applying MVC architecture, clean code principles, and Rails best practices.

## Features

- **Content Management:** Create, view, update, and delete content.
- **Multilingual Support:** Manage Arabic, English, and Italian content.
- **Translation Management:** Create and edit translations independently.
- **Content Relationships:** Link translated content to its original Arabic content.
- **Image Management:** Upload, store, display, and manage content images.
- **Language Filtering:** Filter content based on the selected translation language.
- **Responsive UI:** User-friendly interface for different screen sizes.

## Technologies Used

- Ruby
- Ruby on Rails 8
- SQLite
- HTML5
- CSS3
- ERB Templates

## Architecture & Code Organization

The project follows the **Model-View-Controller (MVC)** architecture.

It also applies several software engineering principles:

- **Fat Models, Skinny Controllers:** Database queries and business logic are handled within Models, keeping Controllers focused on handling requests and responses.
- **DRY:** Avoiding unnecessary code duplication.
- **SOLID Principles:** Writing maintainable and well-structured code.
- **Separation of Concerns:** Keeping database operations, file management, and presentation responsibilities separate.

A dedicated image service handles image file operations, keeping file management separate from database logic.

## Database Structure

The application uses two main models:

### Language
Stores the supported languages.

### Content
Stores original content and its translations.

Each content record belongs to a language. Translated records reference their original Arabic content through a self-referencing relationship.

## Getting Started

### 1. Clone the Repository

```bash
git clone -b development https://github.com/Mahmoud3301/Rails_Ruby_CMS_System.git
```

### 2. Navigate to the Project Directory

```bash
cd Rails_Ruby_CMS_System
```

### 3. Install Dependencies

```bash
bundle install
```

### 4. Set Up the Database

```bash
bin/rails db:create
bin/rails db:migrate
```

### 5. Start the Application

```bash
bin/rails server
```

Open your browser and visit:

```text
http://localhost:3000
```

## Project Structure

```text
app/
├── controllers/
├── models/
├── services/
└── views/
config/
db/
public/
storage/
```

## Future Improvements

- Automated testing.
- Additional language support.
- Enhanced content search and filtering.
- Improved content management capabilities.

## Author

**Mahmoud Saeed Mansour**

- GitHub: [Mahmoud3301](https://github.com/Mahmoud3301)
- Portfolio: [Personal Portfolio](https://mahmoud3301.github.io/mypersonalweb/)
- LinkedIn: [Mahmoud Saeed](https://www.linkedin.com/in/mahmoud-saeed-928623252/)

---

<p align="center">
  Built with Ruby on Rails.
</p>
