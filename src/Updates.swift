import AppKit

// Asks GitHub for the latest release: weekly at launch (can be turned off) or from the app menu.
// Only tells about a newer version; downloading is up to the user
final class Updates: ObservableObject {
	static let shared = Updates()
	static let releasePage = URL(string: "https://github.com/aik099/video-inspector/releases/latest")!
	static let automaticKey = "CheckForUpdatesWeekly"
	private static let api = URL(string: "https://api.github.com/repos/aik099/video-inspector/releases/latest")!
	private static let lastCheckKey = "LastUpdateCheck"
	private static let latestVersionKey = "LatestVersion"
	private static let interval: TimeInterval = 7 * 24 * 3600

	// Newer version than this app; remembered, so the notice stays between weekly checks
	@Published private(set) var available: String?
	private let current = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""

	private init() {
		UserDefaults.standard.register(defaults: [Self.automaticKey: true])
		showIfNewer(UserDefaults.standard.string(forKey: Self.latestVersionKey))
	}

	// Silent: a failed check is repeated at the next launch
	func checkIfDue() {
		let defaults = UserDefaults.standard
		let lastCheck = defaults.object(forKey: Self.lastCheckKey) as? Date ?? .distantPast
		guard defaults.bool(forKey: Self.automaticKey), Date().timeIntervalSince(lastCheck) > Self.interval else { return }
		fetch { _ in }
	}

	// Menu command: always answers
	func checkNow() {
		fetch { result in
			let alert = NSAlert()
			switch result {
			case .success where self.available != nil:
				alert.messageText = "Video Inspector \(self.available!) is available"
				alert.informativeText = "You have version \(self.current)."
				alert.addButton(withTitle: "Open Download Page")
				alert.addButton(withTitle: "Later")
				if alert.runModal() == .alertFirstButtonReturn { NSWorkspace.shared.open(Self.releasePage) }
			case .success:
				alert.messageText = "You're up to date"
				alert.informativeText = "Video Inspector \(self.current) is the latest version."
				alert.runModal()
			case .failure(let error):
				alert.messageText = "Couldn't check for updates"
				alert.informativeText = error.localizedDescription
				alert.runModal()
			}
		}
	}

	private func fetch(completion: @escaping (Result<Void, Error>) -> Void) {
		// The local cache could repeat an old answer
		let request = URLRequest(url: Self.api, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
		URLSession.shared.dataTask(with: request) { data, _, error in
			let latest = data.flatMap(Self.version(fromRelease:))
			DispatchQueue.main.async {
				Log.debug("update check: current \(self.current), latest \(latest ?? "unknown")")
				guard let latest else {
					// Also covers GitHub's error replies, e.g. its request limit
					completion(.failure(error ?? URLError(.badServerResponse)))
					return
				}
				UserDefaults.standard.set(Date(), forKey: Self.lastCheckKey)
				UserDefaults.standard.set(latest, forKey: Self.latestVersionKey)
				self.showIfNewer(latest)
				completion(.success(()))
			}
		}.resume()
	}

	private func showIfNewer(_ version: String?) {
		available = version.flatMap { Self.isNewer($0, than: current) ? $0 : nil }
	}

	// GitHub's release JSON -> version; tag "v1.2.0" or "1.2.0"
	static func version(fromRelease data: Data) -> String? {
		guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
			let tag = root["tag_name"] as? String
		else { return nil }
		return tag.hasPrefix("v") ? String(tag.dropFirst()) : tag
	}

	static func isNewer(_ version: String, than current: String) -> Bool {
		version.compare(current, options: .numeric) == .orderedDescending
	}
}
