;; TrailBlazer - A Bitcoin-native achievement and recognition platform on Stacks
;; This contract manages pioneer profiles, challenge tracking, and badge distribution

(define-constant EXPEDITION-LEADER tx-sender)
(define-constant ERR-UNAUTHORIZED-ACCESS (err u401))
(define-constant ERR-INSUFFICIENT-PROGRESS (err u402))
(define-constant ERR-INVALID-CHALLENGE (err u403))
(define-constant ERR-BADGE-AWARDED (err u404))
(define-constant ERR-CHALLENGE-LOCKED (err u405))

;; Data structures
(define-map pioneers
  { pioneer: principal }
  {
    trailblazer-rank: uint,
    achievement-tokens: uint,
    badges-collected: uint,
    challenges-conquered: uint,
    last-expedition: uint
  }
)

(define-map challenges
  { challenge-id: uint }
  {
    objective: (string-ascii 50),
    badge-value: uint,
    difficulty-rating: uint,
    is-active: bool
  }
)

(define-map pioneer-challenge-records
  { pioneer: principal, challenge-id: uint }
  {
    progress-status: uint,
    badge-granted: bool,
    completion-block: uint
  }
)

(define-data-var challenge-ledger uint u0)
(define-data-var total-badges-awarded uint u0)

;; Initialize a new pioneer
(define-public (enlist-pioneer)
  (let ((pioneer-record (map-get? pioneers { pioneer: tx-sender })))
    (if (is-some pioneer-record)
      (err u406) ;; Pioneer already enlisted
      (ok (map-set pioneers
        { pioneer: tx-sender }
        {
          trailblazer-rank: u1,
          achievement-tokens: u0,
          badges-collected: u0,
          challenges-conquered: u0,
          last-expedition: u0
        }
      ))
    )
  )
)

;; Create a new challenge (leader only)
(define-public (announce-challenge (objective (string-ascii 50)) (badge-value uint) (difficulty-rating uint))
  (if (is-eq tx-sender EXPEDITION-LEADER)
    (let ((new-challenge-id (var-get challenge-ledger)))
      (map-set challenges
        { challenge-id: new-challenge-id }
        {
          objective: objective,
          badge-value: badge-value,
          difficulty-rating: difficulty-rating,
          is-active: true
        }
      )
      (var-set challenge-ledger (+ new-challenge-id u1))
      (ok new-challenge-id)
    )
    ERR-UNAUTHORIZED-ACCESS
  )
)

;; Start working toward challenge
(define-public (embark-challenge (challenge-id uint))
  (let ((challenge-info (map-get? challenges { challenge-id: challenge-id })))
    (if (is-none challenge-info)
      ERR-INVALID-CHALLENGE
      (if (not (get is-active (unwrap! challenge-info ERR-INVALID-CHALLENGE)))
        ERR-CHALLENGE-LOCKED
        (ok (map-set pioneer-challenge-records
          { pioneer: tx-sender, challenge-id: challenge-id }
          {
            progress-status: u0,
            badge-granted: false,
            completion-block: u0
          }
        ))
      )
    )
  )
)

;; Complete challenge and earn badge
(define-public (conquer-challenge (challenge-id uint) (effort-rating uint))
  (let (
    (challenge-info (map-get? challenges { challenge-id: challenge-id }))
    (pioneer-data (map-get? pioneers { pioneer: tx-sender }))
    (challenge-record (map-get? pioneer-challenge-records { pioneer: tx-sender, challenge-id: challenge-id }))
  )
    (if (is-none challenge-info)
      ERR-INVALID-CHALLENGE
      (if (is-none pioneer-data)
        (err u407) ;; Pioneer not enlisted
        (if (is-none challenge-record)
          (err u408) ;; Challenge not embarked
          (if (get badge-granted (unwrap! challenge-record ERR-CHALLENGE-LOCKED))
            ERR-BADGE-AWARDED
            (let (
              (badge (get badge-value (unwrap! challenge-info ERR-INVALID-CHALLENGE)))
              (current-pioneer (unwrap! pioneer-data (err u407)))
              (new-achievements (+ (get achievement-tokens current-pioneer) u35))
              (new-badges (+ (get badges-collected current-pioneer) badge))
              (new-rank (/ new-achievements u100))
            )
              (map-set pioneer-challenge-records
                { pioneer: tx-sender, challenge-id: challenge-id }
                {
                  progress-status: u100,
                  badge-granted: true,
                  completion-block: u1
                }
              )
              (map-set pioneers
                { pioneer: tx-sender }
                {
                  trailblazer-rank: (if (> new-rank (get trailblazer-rank current-pioneer)) new-rank (get trailblazer-rank current-pioneer)),
                  achievement-tokens: new-achievements,
                  badges-collected: new-badges,
                  challenges-conquered: (+ (get challenges-conquered current-pioneer) u1),
                  last-expedition: u0
                }
              )
              (var-set total-badges-awarded (+ (var-get total-badges-awarded) badge))
              (ok { badge: badge, new-rank: new-rank })
            )
          )
        )
      )
    )
  )
)

;; Claim accumulated badges
(define-public (showcase-badges)
  (let ((pioneer-data (map-get? pioneers { pioneer: tx-sender })))
    (if (is-none pioneer-data)
      (err u407)
      (let ((displayable-badges (get badges-collected (unwrap! pioneer-data (err u407)))))
        (if (> displayable-badges u0)
          (ok {
            showcased-badges: displayable-badges,
            remaining-badges: u0
          })
          (err u402)
        )
      )
    )
  )
)

;; Read-only functions
(define-read-only (get-pioneer-profile (pioneer principal))
  (map-get? pioneers { pioneer: pioneer })
)

(define-read-only (get-challenge-info (challenge-id uint))
  (map-get? challenges { challenge-id: challenge-id })
)

(define-read-only (get-pioneer-challenge-record (pioneer principal) (challenge-id uint))
  (map-get? pioneer-challenge-records { pioneer: pioneer, challenge-id: challenge-id })
)

(define-read-only (get-total-badges-awarded)
  (var-get total-badges-awarded)
)