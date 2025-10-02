;; ReadRewards - Incentivized Reading Platform with Tokens
;; Track reading progress, join book clubs, earn rewards

(define-constant platform-admin tx-sender)
(define-constant err-admin-required (err u600))
(define-constant err-does-not-exist (err u601))
(define-constant err-exists (err u602))
(define-constant err-bad-data (err u603))

(define-constant reward-name "ReadRewards Point")
(define-constant reward-code "RRP")
(define-constant total-cap u90000000000)

(define-constant fiction-points u3000000)
(define-constant nonfiction-points u4000000)
(define-constant biography-points u4500000)
(define-constant technical-points u5500000)

(define-data-var points-issued uint u0)
(define-data-var reading-log-id uint u1)
(define-data-var club-id uint u1)

(define-map point-balances principal uint)

(define-map readers
  principal
  {
    reader-handle: (string-ascii 24),
    books-finished: uint,
    pages-read: uint,
    reader-level: uint,
    reading-streak: uint,
    registered-at: uint
  }
)

(define-map reading-logs
  uint
  {
    reader: principal,
    genre: (string-ascii 12),
    book-title: (string-ascii 72),
    author: (string-ascii 48),
    pages: uint,
    completion-date: uint,
    reviewed: bool
  }
)

(define-map book-clubs
  uint
  {
    founder: principal,
    club-name: (string-ascii 44),
    reading-goal: (string-ascii 100),
    pages-target: uint,
    months-duration: uint,
    members: uint,
    reward-pot: uint,
    accepting: bool
  }
)

(define-map club-members
  { club-id: uint, reader: principal }
  {
    pages-contributed: uint,
    goal-achieved: bool
  }
)

(define-read-only (get-reward-name)
  (ok reward-name)
)

(define-read-only (get-reward-code)
  (ok reward-code)
)

(define-read-only (check-points (account principal))
  (ok (default-to u0 (map-get? point-balances account)))
)

(define-private (award-points (recipient principal) (points uint))
  (let (
    (balance (default-to u0 (map-get? point-balances recipient)))
    (updated-balance (+ balance points))
    (updated-total (+ (var-get points-issued) points))
  )
    (asserts! (<= updated-total total-cap) err-bad-data)
    (map-set point-balances recipient updated-balance)
    (var-set points-issued updated-total)
    (ok points)
  )
)

(define-public (log-book-completion (genre (string-ascii 12)) (title (string-ascii 72)) (author (string-ascii 48)) (page-count uint))
  (let (
    (log-id (var-get reading-log-id))
    (reader-info (default-to 
      {reader-handle: "", books-finished: u0, pages-read: u0, reader-level: u1, reading-streak: u0, registered-at: block-height}
      (map-get? readers tx-sender)))
  )
    (asserts! (> page-count u0) err-bad-data)
    (asserts! (> (len title) u0) err-bad-data)
    
    (map-set reading-logs log-id {
      reader: tx-sender,
      genre: genre,
      book-title: title,
      author: author,
      pages: page-count,
      completion-date: block-height,
      reviewed: false
    })
    
    (map-set readers tx-sender
      (merge reader-info {
        books-finished: (+ (get books-finished reader-info) u1),
        pages-read: (+ (get pages-read reader-info) page-count),
        reader-level: (+ (get reader-level reader-info) (/ page-count u200))
      })
    )
    
    (let (
      (points (if (is-eq genre "fiction") fiction-points
              (if (is-eq genre "nonfiction") nonfiction-points
              (if (is-eq genre "biography") biography-points
              technical-points))))
    )
      (try! (award-points tx-sender points))
    )
    
    (var-set reading-log-id (+ log-id u1))
    (ok log-id)
  )
)

(define-public (create-book-club (name (string-ascii 44)) (goal (string-ascii 100)) (pages-needed uint) (months uint))
  (let (
    (new-club-id (var-get club-id))
  )
    (asserts! (> pages-needed u0) err-bad-data)
    (asserts! (and (> months u0) (<= months u24)) err-bad-data)
    
    (map-set book-clubs new-club-id {
      founder: tx-sender,
      club-name: name,
      reading-goal: goal,
      pages-target: pages-needed,
      months-duration: months,
      members: u0,
      reward-pot: u0,
      accepting: true
    })
    
    (var-set club-id (+ new-club-id u1))
    (ok new-club-id)
  )
)

(define-public (join-book-club (club-num uint))
  (let (
    (club-data (unwrap! (map-get? book-clubs club-num) err-does-not-exist))
  )
    (asserts! (get accepting club-data) err-bad-data)
    (asserts! (is-none (map-get? club-members {club-id: club-num, reader: tx-sender})) err-exists)
    
    (map-set club-members {club-id: club-num, reader: tx-sender} {
      pages-contributed: u0,
      goal-achieved: false
    })
    
    (map-set book-clubs club-num
      (merge club-data {members: (+ (get members club-data) u1)})
    )
    (ok true)
  )
)

(define-public (update-reader-handle (handle (string-ascii 24)))
  (let (
    (info (default-to 
      {reader-handle: "", books-finished: u0, pages-read: u0, reader-level: u1, reading-streak: u0, registered-at: block-height}
      (map-get? readers tx-sender)))
  )
    (asserts! (> (len handle) u0) err-bad-data)
    (map-set readers tx-sender (merge info {reader-handle: handle}))
    (ok true)
  )
)

(define-read-only (get-reader-stats (reader-addr principal))
  (map-get? readers reader-addr)
)

(define-read-only (get-reading-log (log-id uint))
  (map-get? reading-logs log-id)
)

(define-read-only (get-club-details (club-num uint))
  (map-get? book-clubs club-num)
)

(define-read-only (get-membership (club-num uint) (reader-addr principal))
  (map-get? club-members {club-id: club-num, reader: reader-addr})
)

(define-public (review-reading-log (log-id uint))
  (let (
    (log-entry (unwrap! (map-get? reading-logs log-id) err-does-not-exist))
  )
    (asserts! (is-eq tx-sender platform-admin) err-admin-required)
    (map-set reading-logs log-id (merge log-entry {reviewed: true}))
    (ok true)
  )
)