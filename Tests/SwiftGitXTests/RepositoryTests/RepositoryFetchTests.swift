import Foundation
import SwiftGitX
import Testing

@Suite("Repository - Fetch", .tags(.repository, .operation, .fetch))
final class RepositoryFetchTests: SwiftGitXTest {
    @Test("Fetch from remote repository")
    func fetchFromRemote() async throws {
        // Create remote repository
        let remoteRepository = mockRepository(suffix: "--remote")

        // Create mock commit in the remote repository
        try remoteRepository.mockCommit()

        // Create local repository
        let localRepository = mockRepository(suffix: "--local")

        // Add remote repository to the local repository
        try localRepository.remote.add(named: "origin", at: remoteRepository.workingDirectory)

        // Fetch the commit from the remote repository
        try await localRepository.fetch()

        // Check if the remote branch is fetched
        let remoteBranch = try localRepository.branch.get(named: "origin/main")
        #expect(try remoteBranch.target.id == remoteRepository.HEAD.target.id)
    }

    private func fetchFromRealRemote(remote: String) async throws {
        let path = URL(fileURLWithPath: "/tmp/clone-and-fetch")
        try FileManager.default.removeItem(at: path)
        let repo = try Repository.create(at: path)

        guard let remoteUrl = URL(string: remote) else {
            Issue.record("Must be real URL")
            return
        }
        try repo.remote.add(named: "origin", at: remoteUrl)
        try await repo.fetch()
    }

    @Test() func fetchFromRealGitRemote() async throws {
        try await fetchFromRealRemote(remote: "git@github.com:ibrahimcetin/SwiftGitX.git")
    }

    @Test() func fetchFromRealHttpsRemote() async throws {
        try await fetchFromRealRemote(remote: "https://github.com/ibrahimcetin/SwiftGitX")
    }
}
