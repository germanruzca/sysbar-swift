import Foundation

class AppSettings {
    static let shared = AppSettings()

    static let defaultWhitelist: [String] = [
        "npm run", "npm start", "npx ", "pnpm run", "pnpm dev",
        "yarn dev", "yarn start",
        "next dev", "next start", "vite", "webpack serve",
        "react-scripts start", "ng serve", "nuxt", "remix dev",
        "astro dev", "turbo run dev", "turbo dev",
        "esbuild", "parcel", "nodemon", "ts-node", "tsx ",
        "live-server", "http-server",
        "uvicorn", "gunicorn", "flask run",
        "python -m http.server", "python manage.py runserver",
        "streamlit run", "jupyter",
        "rails server", "rails s",
        "php artisan serve", "php -S",
        "go run", "cargo run", "cargo watch",
        "docker compose", "docker-compose",
        "kubectl proxy", "terraform",
        "hugo server", "jekyll serve",
        "claude",
        "ollama serve", "ollama run",
        "mongod", "redis-server", "postgres"
    ]

    private let defaults = UserDefaults.standard

    private init() {
        defaults.register(defaults: [
            "portDetection": true,
            "refreshInterval": 2.5,
            "showCountInMenuBar": true,
            "launchAtLogin": false
        ])
    }

    var portDetection: Bool {
        get { defaults.bool(forKey: "portDetection") }
        set { defaults.set(newValue, forKey: "portDetection") }
    }

    var refreshInterval: Double {
        get { defaults.double(forKey: "refreshInterval") }
        set { defaults.set(newValue, forKey: "refreshInterval") }
    }

    var showCountInMenuBar: Bool {
        get { defaults.bool(forKey: "showCountInMenuBar") }
        set { defaults.set(newValue, forKey: "showCountInMenuBar") }
    }

    var launchAtLogin: Bool {
        get { defaults.bool(forKey: "launchAtLogin") }
        set { defaults.set(newValue, forKey: "launchAtLogin") }
    }

    var whitelist: [String] {
        get {
            guard let data = defaults.data(forKey: "whitelist"),
                  let list = try? JSONDecoder().decode([String].self, from: data)
            else { return Self.defaultWhitelist }
            return list
        }
        set {
            let data = try? JSONEncoder().encode(newValue)
            defaults.set(data, forKey: "whitelist")
        }
    }
}
