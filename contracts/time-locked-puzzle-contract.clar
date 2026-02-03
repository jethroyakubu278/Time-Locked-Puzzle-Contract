(define-constant contract-owner tx-sender)

(define-constant err-owner-only (err u100))
(define-constant err-puzzle-not-found (err u101))
(define-constant err-puzzle-already-solved (err u102))
(define-constant err-puzzle-locked (err u103))
(define-constant err-incorrect-solution (err u104))
(define-constant err-insufficient-reward (err u105))
(define-constant err-unauthorized (err u106))
(define-constant err-puzzle-expired (err u107))
(define-constant err-puzzle-not-expired (err u108))
(define-constant err-invalid-timelock (err u109))
(define-constant err-hint-not-found (err u110))
(define-constant err-hint-locked (err u111))
(define-constant err-hint-already-exists (err u112))
(define-constant err-insufficient-hint-payment (err u113))
(define-constant err-max-hints-reached (err u114))
(define-constant err-leaderboard-full (err u115))
(define-constant err-season-not-active (err u116))
(define-constant err-invalid-amount (err u117))
(define-constant err-cancel-window-closed (err u118))
(define-constant err-no-sponsorship (err u119))
(define-constant err-exceeds-contribution (err u120))
(define-constant err-withdraw-window-closed (err u121))

(define-data-var puzzle-counter uint u0)
(define-data-var min-reward uint u1000000)
(define-data-var hint-price uint u100000)
(define-data-var season-start-height uint u0)
(define-data-var season-duration uint u4320)
(define-data-var current-season uint u1)

(define-map puzzles
  uint
  {
    creator: principal,
    puzzle-hash: (buff 32),
    reward: uint,
    unlock-height: uint,
    expiry-height: uint,
    solved: bool,
    solver: (optional principal),
    created-height: uint
  }
)

(define-map user-puzzles
  principal
  (list 100 uint)
)

(define-map puzzle-solutions
  uint
  (buff 32)
)

(define-map user-stats
  principal
  {
    puzzles-created: uint,
    puzzles-solved: uint,
    total-rewards-earned: uint,
    total-rewards-spent: uint
  }
)

(define-map puzzle-hints
  { puzzle-id: uint, hint-id: uint }
  {
    encrypted-hint: (string-ascii 256),
    unlock-height: uint,
    hint-price: uint,
    created-height: uint
  }
)

(define-map puzzle-hint-count
  uint
  uint
)

(define-map user-hint-purchases
  { user: principal, puzzle-id: uint, hint-id: uint }
  uint
)

(define-map puzzle-sponsors
  { puzzle-id: uint, sponsor: principal }
  uint
)

(define-map global-leaderboard
  principal
  {
    total-score: uint,
    rank: uint,
    last-updated: uint
  }
)

(define-map season-leaderboard
  { season: uint, user: principal }
  {
    season-score: uint,
    puzzles-solved: uint,
    season-rank: uint,
    fastest-solve: uint
  }
)

(define-map user-achievements
  principal
  {
    speed-demon: uint,
    puzzle-master: uint,
    first-solver: uint,
    hint-free-solves: uint
  }
)

(define-data-var leaderboard-size uint u0)

(define-read-only (get-puzzle (puzzle-id uint))
  (map-get? puzzles puzzle-id)
)

(define-read-only (get-puzzle-solution (puzzle-id uint))
  (map-get? puzzle-solutions puzzle-id)
)

(define-read-only (get-user-puzzles (user principal))
  (default-to (list) (map-get? user-puzzles user))
)

(define-read-only (get-user-stats (user principal))
  (default-to 
    { puzzles-created: u0, puzzles-solved: u0, total-rewards-earned: u0, total-rewards-spent: u0 }
    (map-get? user-stats user)
  )
)

(define-read-only (get-puzzle-count)
  (var-get puzzle-counter)
)

(define-read-only (get-min-reward)
  (var-get min-reward)
)

(define-read-only (get-hint-price)
  (var-get hint-price)
)

(define-read-only (get-sponsor-contribution (puzzle-id uint) (sponsor principal))
  (default-to u0 (map-get? puzzle-sponsors { puzzle-id: puzzle-id, sponsor: sponsor }))
)

(define-read-only (get-puzzle-hint (puzzle-id uint) (hint-id uint))
  (map-get? puzzle-hints { puzzle-id: puzzle-id, hint-id: hint-id })
)

(define-read-only (get-puzzle-hint-count (puzzle-id uint))
  (default-to u0 (map-get? puzzle-hint-count puzzle-id))
)

(define-read-only (has-purchased-hint (user principal) (puzzle-id uint) (hint-id uint))
  (is-some (map-get? user-hint-purchases { user: user, puzzle-id: puzzle-id, hint-id: hint-id }))
)

(define-read-only (is-hint-unlocked (puzzle-id uint) (hint-id uint))
  (match (get-puzzle-hint puzzle-id hint-id)
    hint-data (>= stacks-block-height (get unlock-height hint-data))
    false
  )
)

(define-read-only (get-available-hints (puzzle-id uint))
  (get-puzzle-hint-count puzzle-id)
)

(define-read-only (get-global-rank (user principal))
  (default-to 
    { total-score: u0, rank: u0, last-updated: u0 }
    (map-get? global-leaderboard user)
  )
)

(define-read-only (get-season-rank (season uint) (user principal))
  (default-to 
    { season-score: u0, puzzles-solved: u0, season-rank: u0, fastest-solve: u0 }
    (map-get? season-leaderboard { season: season, user: user })
  )
)

(define-read-only (get-user-achievements (user principal))
  (default-to 
    { speed-demon: u0, puzzle-master: u0, first-solver: u0, hint-free-solves: u0 }
    (map-get? user-achievements user)
  )
)

(define-read-only (get-current-season)
  (var-get current-season)
)

(define-read-only (get-season-end-height)
  (+ (var-get season-start-height) (var-get season-duration))
)

(define-read-only (is-season-active)
  (< stacks-block-height (get-season-end-height))
)

(define-read-only (is-puzzle-active (puzzle-id uint))
  (match (get-puzzle puzzle-id)
    puzzle-data (and 
                  (not (get solved puzzle-data))
                  (>= stacks-block-height (get unlock-height puzzle-data))
                  (< stacks-block-height (get expiry-height puzzle-data))
                )
    false
  )
)

(define-read-only (is-puzzle-expired (puzzle-id uint))
  (match (get-puzzle puzzle-id)
    puzzle-data (>= stacks-block-height (get expiry-height puzzle-data))
    false
  )
)

(define-read-only (can-reclaim-puzzle (puzzle-id uint) (caller principal))
  (match (get-puzzle puzzle-id)
    puzzle-data (and 
                  (is-eq (get creator puzzle-data) caller)
                  (not (get solved puzzle-data))
                  (>= stacks-block-height (get expiry-height puzzle-data))
                )
    false
  )
)

(define-private (update-user-stats-created (user principal) (reward uint))
  (let 
    (
      (current-stats (get-user-stats user))
      (new-stats (merge current-stats {
        puzzles-created: (+ (get puzzles-created current-stats) u1),
        total-rewards-spent: (+ (get total-rewards-spent current-stats) reward)
      }))
    )
    (map-set user-stats user new-stats)
  )
)

(define-private (update-user-stats-solved (user principal) (reward uint))
  (let 
    (
      (current-stats (get-user-stats user))
      (new-stats (merge current-stats {
        puzzles-solved: (+ (get puzzles-solved current-stats) u1),
        total-rewards-earned: (+ (get total-rewards-earned current-stats) reward)
      }))
    )
    (map-set user-stats user new-stats)
  )
)

(define-private (add-puzzle-to-user (user principal) (puzzle-id uint))
  (let 
    (
      (current-puzzles (get-user-puzzles user))
      (new-puzzles (unwrap-panic (as-max-len? (append current-puzzles puzzle-id) u100)))
    )
    (map-set user-puzzles user new-puzzles)
  )
)

(define-private (calculate-score (reward uint) (solve-speed uint))
  (let
    (
      (base-score (/ reward u1000))
      (speed-bonus (if (< solve-speed u10) u50 (if (< solve-speed u100) u20 u5)))
    )
    (+ base-score speed-bonus)
  )
)

(define-private (update-leaderboard (user principal) (score uint))
  (let
    (
      (current-rank (get-global-rank user))
      (current-score (get total-score current-rank))
      (new-score (+ current-score score))
      (new-rank-data {
        total-score: new-score,
        rank: u0,
        last-updated: stacks-block-height
      })
    )
    (map-set global-leaderboard user new-rank-data)
    (var-set leaderboard-size (+ (var-get leaderboard-size) u1))
  )
)

(define-private (update-season-stats (user principal) (score uint) (solve-time uint))
  (let
    (
      (current-season-id (var-get current-season))
      (current-stats (get-season-rank current-season-id user))
      (current-fastest (get fastest-solve current-stats))
      (new-fastest (if (or (is-eq current-fastest u0) (< solve-time current-fastest)) solve-time current-fastest))
      (new-season-data {
        season-score: (+ (get season-score current-stats) score),
        puzzles-solved: (+ (get puzzles-solved current-stats) u1),
        season-rank: u0,
        fastest-solve: new-fastest
      })
    )
    (map-set season-leaderboard { season: current-season-id, user: user } new-season-data)
  )
)

(define-private (update-achievements (user principal) (solve-time uint) (used-hint bool))
  (let
    (
      (current-achievements (get-user-achievements user))
      (is-speed-solve (< solve-time u10))
      (new-achievements {
        speed-demon: (if is-speed-solve (+ (get speed-demon current-achievements) u1) (get speed-demon current-achievements)),
        puzzle-master: (+ (get puzzle-master current-achievements) u1),
        first-solver: (get first-solver current-achievements),
        hint-free-solves: (if (not used-hint) (+ (get hint-free-solves current-achievements) u1) (get hint-free-solves current-achievements))
      })
    )
    (map-set user-achievements user new-achievements)
  )
)

(define-public (set-min-reward (new-min-reward uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set min-reward new-min-reward)
    (ok true)
  )
)

(define-public (set-hint-price (new-hint-price uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set hint-price new-hint-price)
    (ok true)
  )
)

(define-public (start-new-season)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (is-season-active)) err-season-not-active)
    (var-set current-season (+ (var-get current-season) u1))
    (var-set season-start-height stacks-block-height)
    (ok (var-get current-season))
  )
)

(define-public (set-season-duration (new-duration uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set season-duration new-duration)
    (ok true)
  )
)

(define-public (create-puzzle 
  (puzzle-hash (buff 32)) 
  (timelock-blocks uint) 
  (expiry-blocks uint)
)
  (let
    (
      (puzzle-id (+ (var-get puzzle-counter) u1))
      (reward (stx-get-balance tx-sender))
      (unlock-height (+ stacks-block-height timelock-blocks))
      (expiry-height (+ unlock-height expiry-blocks))
    )
    (asserts! (>= reward (var-get min-reward)) err-insufficient-reward)
    (asserts! (> timelock-blocks u0) err-invalid-timelock)
    (asserts! (> expiry-blocks u0) err-invalid-timelock)
    
    (try! (stx-transfer? reward tx-sender (as-contract tx-sender)))
    
    (map-set puzzles puzzle-id {
      creator: tx-sender,
      puzzle-hash: puzzle-hash,
      reward: reward,
      unlock-height: unlock-height,
      expiry-height: expiry-height,
      solved: false,
      solver: none,
      created-height: stacks-block-height
    })
    
    (add-puzzle-to-user tx-sender puzzle-id)
    (update-user-stats-created tx-sender reward)
    (var-set puzzle-counter puzzle-id)
    (map-set puzzle-hint-count puzzle-id u0)
    
    (ok puzzle-id)
  )
)

(define-public (solve-puzzle (puzzle-id uint) (solution (buff 32)))
  (let
    (
      (puzzle-data (unwrap! (get-puzzle puzzle-id) err-puzzle-not-found))
      (expected-hash (get puzzle-hash puzzle-data))
      (solution-hash (sha256 solution))
    )
    (asserts! (not (get solved puzzle-data)) err-puzzle-already-solved)
    (asserts! (>= stacks-block-height (get unlock-height puzzle-data)) err-puzzle-locked)
    (asserts! (< stacks-block-height (get expiry-height puzzle-data)) err-puzzle-expired)
    (asserts! (is-eq solution-hash expected-hash) err-incorrect-solution)
    
    (let 
      (
        (reward (get reward puzzle-data))
        (updated-puzzle (merge puzzle-data {
          solved: true,
          solver: (some tx-sender)
        }))
      )
      (map-set puzzles puzzle-id updated-puzzle)
      (map-set puzzle-solutions puzzle-id solution)
      (update-user-stats-solved tx-sender reward)
      
      (let
        (
          (solve-time (- stacks-block-height (get created-height puzzle-data)))
          (puzzle-score (calculate-score reward solve-time))
          (hint-used (> (get-puzzle-hint-count puzzle-id) u0))
        )
        (update-leaderboard tx-sender puzzle-score)
        (update-season-stats tx-sender puzzle-score solve-time)
        (update-achievements tx-sender solve-time hint-used)
      )
      
      (try! (as-contract (stx-transfer? reward tx-sender tx-sender)))
      (ok true)
    )
  )
)

(define-public (reclaim-puzzle (puzzle-id uint))
  (let
    (
      (puzzle-data (unwrap! (get-puzzle puzzle-id) err-puzzle-not-found))
    )
    (asserts! (is-eq tx-sender (get creator puzzle-data)) err-unauthorized)
    (asserts! (not (get solved puzzle-data)) err-puzzle-already-solved)
    (asserts! (>= stacks-block-height (get expiry-height puzzle-data)) err-puzzle-not-expired)
    
    (let 
      (
        (reward (get reward puzzle-data))
        (updated-puzzle (merge puzzle-data {
          solved: true,
          solver: none
        }))
      )
      (map-set puzzles puzzle-id updated-puzzle)
      
      (try! (as-contract (stx-transfer? reward tx-sender tx-sender)))
      (ok true)
    )
  )
)

(define-public (cancel-puzzle (puzzle-id uint))
  (let
    (
      (puzzle-data (unwrap! (get-puzzle puzzle-id) err-puzzle-not-found))
    )
    (asserts! (is-eq tx-sender (get creator puzzle-data)) err-unauthorized)
    (asserts! (not (get solved puzzle-data)) err-puzzle-already-solved)
    (asserts! (< stacks-block-height (get unlock-height puzzle-data)) err-cancel-window-closed)
    (let 
      (
        (reward (get reward puzzle-data))
        (updated-puzzle (merge puzzle-data {
          solved: true,
          solver: none
        }))
      )
      (map-set puzzles puzzle-id updated-puzzle)
      (try! (as-contract (stx-transfer? reward tx-sender tx-sender)))
      (ok true)
    )
  )
)

(define-public (sponsor-puzzle (puzzle-id uint) (amount uint))
  (let
    (
      (puzzle-data (unwrap! (get-puzzle puzzle-id) err-puzzle-not-found))
      (recipient (as-contract tx-sender))
      (new-reward (+ (get reward puzzle-data) amount))
      (current-contribution (default-to u0 (map-get? puzzle-sponsors { puzzle-id: puzzle-id, sponsor: tx-sender })))
      (updated-contribution (+ current-contribution amount))
    )
    (asserts! (not (get solved puzzle-data)) err-puzzle-already-solved)
    (asserts! (< stacks-block-height (get expiry-height puzzle-data)) err-puzzle-expired)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (>= (stx-get-balance tx-sender) amount) err-insufficient-reward)
    (try! (stx-transfer? amount tx-sender recipient))
    (map-set puzzles puzzle-id (merge puzzle-data { reward: new-reward }))
    (map-set puzzle-sponsors { puzzle-id: puzzle-id, sponsor: tx-sender } updated-contribution)
    (ok new-reward)
  )
)

(define-public (withdraw-sponsorship (puzzle-id uint) (amount uint))
  (let
    (
      (puzzle-data (unwrap! (get-puzzle puzzle-id) err-puzzle-not-found))
      (current (default-to u0 (map-get? puzzle-sponsors { puzzle-id: puzzle-id, sponsor: tx-sender })))
      (new-reward (- (get reward puzzle-data) amount))
      (new-contribution (- current amount))
    )
    (asserts! (not (get solved puzzle-data)) err-puzzle-already-solved)
    (asserts! (< stacks-block-height (get unlock-height puzzle-data)) err-withdraw-window-closed)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (> current u0) err-no-sponsorship)
    (asserts! (>= current amount) err-exceeds-contribution)
    (try! (as-contract (stx-transfer? amount tx-sender tx-sender)))
    (map-set puzzles puzzle-id (merge puzzle-data { reward: new-reward }))
    (map-set puzzle-sponsors { puzzle-id: puzzle-id, sponsor: tx-sender } new-contribution)
    (ok new-reward)
  )
)
(define-public (create-hint 
  (puzzle-id uint) 
  (encrypted-hint (string-ascii 256)) 
  (unlock-delay-blocks uint)
)
  (let
    (
      (puzzle-data (unwrap! (get-puzzle puzzle-id) err-puzzle-not-found))
      (current-hint-count (get-puzzle-hint-count puzzle-id))
      (new-hint-id (+ current-hint-count u1))
      (puzzle-unlock-height (get unlock-height puzzle-data))
      (hint-unlock-height (+ puzzle-unlock-height unlock-delay-blocks))
    )
    (asserts! (is-eq tx-sender (get creator puzzle-data)) err-unauthorized)
    (asserts! (not (get solved puzzle-data)) err-puzzle-already-solved)
    (asserts! (<= new-hint-id u10) err-max-hints-reached)
    (asserts! (< hint-unlock-height (get expiry-height puzzle-data)) err-invalid-timelock)
    
    (map-set puzzle-hints 
      { puzzle-id: puzzle-id, hint-id: new-hint-id }
      {
        encrypted-hint: encrypted-hint,
        unlock-height: hint-unlock-height,
        hint-price: (var-get hint-price),
        created-height: stacks-block-height
      }
    )
    
    (map-set puzzle-hint-count puzzle-id new-hint-id)
    (ok new-hint-id)
  )
)

(define-public (purchase-hint (puzzle-id uint) (hint-id uint))
  (let
    (
      (hint-data (unwrap! (get-puzzle-hint puzzle-id hint-id) err-hint-not-found))
      (puzzle-data (unwrap! (get-puzzle puzzle-id) err-puzzle-not-found))
      (payment-amount (get hint-price hint-data))
      (puzzle-creator (get creator puzzle-data))
    )
    (asserts! (not (get solved puzzle-data)) err-puzzle-already-solved)
    (asserts! (>= stacks-block-height (get unlock-height hint-data)) err-hint-locked)
    (asserts! (< stacks-block-height (get expiry-height puzzle-data)) err-puzzle-expired)
    (asserts! (not (has-purchased-hint tx-sender puzzle-id hint-id)) err-hint-already-exists)
    (asserts! (>= (stx-get-balance tx-sender) payment-amount) err-insufficient-hint-payment)
    
    (try! (stx-transfer? payment-amount tx-sender puzzle-creator))
    
    (map-set user-hint-purchases 
      { user: tx-sender, puzzle-id: puzzle-id, hint-id: hint-id }
      stacks-block-height
    )
    
    (ok (get encrypted-hint hint-data))
  )
)

(define-public (get-purchased-hint (puzzle-id uint) (hint-id uint))
  (let
    (
      (hint-data (unwrap! (get-puzzle-hint puzzle-id hint-id) err-hint-not-found))
      (puzzle-data (unwrap! (get-puzzle puzzle-id) err-puzzle-not-found))
    )
    (asserts! (has-purchased-hint tx-sender puzzle-id hint-id) err-unauthorized)
    (asserts! (>= stacks-block-height (get unlock-height hint-data)) err-hint-locked)
    
    (ok (get encrypted-hint hint-data))
  )
)

(define-read-only (get-active-puzzles)
  (let
    (
      (total-puzzles (var-get puzzle-counter))
    )
    (filter is-puzzle-active (list 
      u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17 u18 u19 u20
      u21 u22 u23 u24 u25 u26 u27 u28 u29 u30 u31 u32 u33 u34 u35 u36 u37 u38 u39 u40
      u41 u42 u43 u44 u45 u46 u47 u48 u49 u50 u51 u52 u53 u54 u55 u56 u57 u58 u59 u60
      u61 u62 u63 u64 u65 u66 u67 u68 u69 u70 u71 u72 u73 u74 u75 u76 u77 u78 u79 u80
      u81 u82 u83 u84 u85 u86 u87 u88 u89 u90 u91 u92 u93 u94 u95 u96 u97 u98 u99 u100
    ))
  )
)

(define-read-only (get-puzzle-info (puzzle-id uint))
  (match (get-puzzle puzzle-id)
    puzzle-data (some {
      puzzle-id: puzzle-id,
      creator: (get creator puzzle-data),
      reward: (get reward puzzle-data),
      unlock-height: (get unlock-height puzzle-data),
      expiry-height: (get expiry-height puzzle-data),
      solved: (get solved puzzle-data),
      solver: (get solver puzzle-data),
      created-height: (get created-height puzzle-data),
      is-active: (is-puzzle-active puzzle-id),
      is-expired: (is-puzzle-expired puzzle-id),
      blocks-until-unlock: (if (< stacks-block-height (get unlock-height puzzle-data)) 
                            (- (get unlock-height puzzle-data) stacks-block-height) 
                            u0),
      blocks-until-expiry: (if (< stacks-block-height (get expiry-height puzzle-data))
                            (- (get expiry-height puzzle-data) stacks-block-height)
                            u0)
    })
    none
  )
)

(define-read-only (verify-solution (puzzle-id uint) (solution (buff 32)))
  (match (get-puzzle puzzle-id)
    puzzle-data (is-eq (sha256 solution) (get puzzle-hash puzzle-data))
    false
  )
)
