;; LingoQuest - Language Learning Game on Stacks Blockchain
;; A game where players solve language puzzles and earn tokens

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-puzzle-not-found (err u101))
(define-constant err-already-solved (err u102))
(define-constant err-incorrect-answer (err u103))
(define-constant err-insufficient-balance (err u104))

;; Token reward per puzzle
(define-constant reward-amount u100)

;; Data Variables
(define-data-var puzzle-counter uint u0)

;; Data Maps
(define-map puzzles
  uint
  {
    question: (string-ascii 200),
    answer-hash: (buff 32),
    difficulty: uint,
    reward: uint,
    active: bool
  }
)

(define-map player-scores
  principal
  {
    total-points: uint,
    puzzles-solved: uint,
    tokens-earned: uint
  }
)

(define-map puzzle-solutions
  { player: principal, puzzle-id: uint }
  { solved: bool, timestamp: uint }
)

;; Read-only functions
(define-read-only (get-puzzle (puzzle-id uint))
  (map-get? puzzles puzzle-id)
)

(define-read-only (get-player-score (player principal))
  (default-to 
    { total-points: u0, puzzles-solved: u0, tokens-earned: u0 }
    (map-get? player-scores player)
  )
)

(define-read-only (has-solved-puzzle (player principal) (puzzle-id uint))
  (default-to 
    { solved: false, timestamp: u0 }
    (map-get? puzzle-solutions { player: player, puzzle-id: puzzle-id })
  )
)

(define-read-only (get-puzzle-count)
  (var-get puzzle-counter)
)

;; Private functions
(define-private (hash-answer (answer (string-ascii 100)))
  (sha256 (unwrap-panic (to-consensus-buff? answer)))
)

;; Public functions

;; Add a new puzzle (owner only)
(define-public (create-puzzle 
  (question (string-ascii 200)) 
  (answer (string-ascii 100))
  (difficulty uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (let
      (
        (puzzle-id (+ (var-get puzzle-counter) u1))
        (answer-hash (hash-answer answer))
      )
      (map-set puzzles puzzle-id
        {
          question: question,
          answer-hash: answer-hash,
          difficulty: difficulty,
          reward: (* reward-amount difficulty),
          active: true
        }
      )
      (var-set puzzle-counter puzzle-id)
      (ok puzzle-id)
    )
  )
)

;; Submit an answer to a puzzle
(define-public (submit-answer (puzzle-id uint) (answer (string-ascii 100)))
  (let
    (
      (puzzle (unwrap! (map-get? puzzles puzzle-id) err-puzzle-not-found))
      (player-solution (has-solved-puzzle tx-sender puzzle-id))
      (submitted-hash (hash-answer answer))
    )
    ;; Check if puzzle exists and is active
    (asserts! (get active puzzle) err-puzzle-not-found)
    
    ;; Check if player hasn't already solved this puzzle
    (asserts! (not (get solved player-solution)) err-already-solved)
    
    ;; Check if answer is correct
    (asserts! (is-eq submitted-hash (get answer-hash puzzle)) err-incorrect-answer)
    
    ;; Record the solution
    (map-set puzzle-solutions 
      { player: tx-sender, puzzle-id: puzzle-id }
      { solved: true, timestamp: stacks-block-height }
    )
    
    ;; Update player score
    (let
      (
        (current-score (get-player-score tx-sender))
        (new-points (+ (get total-points current-score) (* (get difficulty puzzle) u10)))
        (new-solved (+ (get puzzles-solved current-score) u1))
        (new-tokens (+ (get tokens-earned current-score) (get reward puzzle)))
      )
      (map-set player-scores tx-sender
        {
          total-points: new-points,
          puzzles-solved: new-solved,
          tokens-earned: new-tokens
        }
      )
      (ok { 
        points-earned: (* (get difficulty puzzle) u10),
        tokens-earned: (get reward puzzle),
        total-points: new-points
      })
    )
  )
)

;; Deactivate a puzzle (owner only)
(define-public (deactivate-puzzle (puzzle-id uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (let
      (
        (puzzle (unwrap! (map-get? puzzles puzzle-id) err-puzzle-not-found))
      )
      (map-set puzzles puzzle-id
        (merge puzzle { active: false })
      )
      (ok true)
    )
  )
)

;; Get leaderboard position (simplified - returns player's stats)
(define-read-only (get-leaderboard-stats (player principal))
  (let
    (
      (stats (get-player-score player))
    )
    {
      player: player,
      total-points: (get total-points stats),
      puzzles-solved: (get puzzles-solved stats),
      tokens-earned: (get tokens-earned stats)
    }
  )
)

;; Initialize with a sample puzzle
(begin
  ;; This would be called during deployment
  ;; Example: "Translate 'Hello' to Spanish" -> "Hola"
  ;; The answer hash would be pre-computed
  true
)