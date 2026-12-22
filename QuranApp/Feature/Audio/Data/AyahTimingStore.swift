//
//  AyahTimingStore.swift
//  QuranApp
//
//  Created by Ali Zaghloul on 21/12/2026
//

import Foundation
import SQLite3

struct AyahTiming {
    let startMs: Int
    let endMs: Int
}

final class AyahTimingStore {

    static let shared = AyahTimingStore()

    private var db: OpaquePointer?
    private var cache: [String: [Int: AyahTiming]] = [:]
    private let lock = NSLock()

    private init() { openDatabase() }

    deinit {
        if let db { sqlite3_close(db) }
    }

    // MARK: - Public API

    func allTimings(reciterId: String, surah: Int) -> [Int: AyahTiming] {
        let key = "\(reciterId)_\(surah)"
        lock.lock()
        if let cached = cache[key] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        let timings = loadTimings(reciterId: reciterId, surah: surah)
        lock.lock()
        cache[key] = timings
        lock.unlock()
        return timings
    }

    func timing(reciterId: String, surah: Int, verse: Int) -> AyahTiming? {
        allTimings(reciterId: reciterId, surah: surah)[verse]
    }

    // MARK: - Database

    private func openDatabase() {
        guard let path = Bundle.main.path(forResource: "ayah_timings", ofType: "sqlite") else {
            return
        }
        sqlite3_open_v2(path, &db, SQLITE_OPEN_READONLY, nil)
    }

    private func loadTimings(reciterId: String, surah: Int) -> [Int: AyahTiming] {
        guard let db else { return [:] }

        let sql = """
            SELECT ti.position, ti.startTimeMs, tr.endTimeMs
            FROM Timing ti
            JOIN Track tr ON tr.id = ti.track_id
            JOIN Reciter r ON r.id = tr.reciter_id
            WHERE r.reciterID = ? AND tr.chapterNumber = ?
            ORDER BY ti.position
            """

        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else { return [:] }
        defer { sqlite3_finalize(stmt) }

        sqlite3_bind_text(stmt, 1, reciterId, -1, SQLITE_TRANSIENT)
        sqlite3_bind_int(stmt, 2, Int32(surah))

        var rows: [(position: Int, startMs: Int, trackEndMs: Int)] = []
        while sqlite3_step(stmt) == SQLITE_ROW {
            let position = Int(sqlite3_column_int(stmt, 0))
            let startMs  = Int(sqlite3_column_int(stmt, 1))
            let trackEnd = Int(sqlite3_column_int(stmt, 2))
            rows.append((position, startMs, trackEnd))
        }

        guard !rows.isEmpty else { return [:] }

        var timings: [Int: AyahTiming] = [:]

        // Verse 0 (Bismillah): file start → position 0 start
        timings[0] = AyahTiming(startMs: 0, endMs: rows[0].startMs)

        // Verse N+1: rows[N].startMs → rows[N+1].startMs (or trackEndMs for last verse)
        for i in 0..<rows.count {
            let start = rows[i].startMs
            let end   = i + 1 < rows.count ? rows[i + 1].startMs : rows[i].trackEndMs
            timings[i + 1] = AyahTiming(startMs: start, endMs: end)
        }

        return timings
    }
}

private let SQLITE_TRANSIENT = unsafeBitCast(-1, to: sqlite3_destructor_type.self)
