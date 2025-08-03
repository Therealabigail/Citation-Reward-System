;; ACADEMIC RESEARCH IMPACT TRACKER - DECENTRALIZED SCHOLARLY REPUTATION SYSTEM
;;
;; Contract Name: Academic Research Impact Tracker
;; Description:
;; A decentralized blockchain platform that revolutionizes academic publishing and research
;; impact measurement. This system creates an immutable, transparent registry of scholarly
;; publications while establishing verifiable citation networks that automatically calculate
;; research impact metrics. Researchers gain token-based rewards for high-quality work that
;; receives citations, creating a merit-driven ecosystem that promotes scholarly excellence.
;; The platform features institutional verification, collaborative authorship tracking, and
;; comprehensive analytics for publications, researchers, and academic disciplines. By
;; leveraging blockchain technology, it ensures academic integrity, prevents manipulation
;; of impact metrics, and provides a unified, global standard for measuring scholarly
;; contributions across all research fields.
;;
;; Key Features:
;; - Immutable publication registry with rich metadata and DOI integration
;; - Automated citation tracking with contextual analysis and impact weighting
;; - Dynamic reputation scoring based on peer recognition and citation quality
;; - Token-based incentive system rewarding impactful research contributions
;; - Institutional verification framework ensuring publication authenticity
;; - Advanced analytics including h-index calculation and discipline comparisons
;; - Multi-author collaboration support with flexible attribution models

;; SYSTEM CONFIGURATION

(define-constant contract-owner tx-sender)
(define-constant minimum-citation-weight u1)
(define-constant maximum-citation-weight u10)
(define-constant initial-researcher-reputation u100)
(define-constant institutional-verification-reward u50)

;; ERROR DEFINITIONS

(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-DUPLICATE-PUBLICATION (err u101))
(define-constant ERR-PUBLICATION-NOT-FOUND (err u102))
(define-constant ERR-SELF-CITATION-PROHIBITED (err u103))
(define-constant ERR-INVALID-CITATION-WEIGHT (err u104))
(define-constant ERR-MALFORMED-INPUT-DATA (err u105))
(define-constant ERR-INSUFFICIENT-TOKEN-BALANCE (err u106))
(define-constant ERR-INSTITUTION-NOT-AUTHORIZED (err u107))
(define-constant ERR-CITATION-ALREADY-EXISTS (err u108))

;; PRIMARY DATA STRUCTURES

;; Comprehensive academic publication storage
(define-map academic-publications
  { publication-identifier: (string-ascii 64) }
  {
    manuscript-title: (string-ascii 256),
    primary-author: principal,
    submission-timestamp: uint,
    research-field: (string-ascii 64),
    publication-abstract: (string-utf8 1024),
    is-institutionally-verified: bool,
    digital-object-identifier: (optional (string-ascii 128))
  }
)

;; Citation relationship mapping with enhanced metadata
(define-map scholarly-citation-links
  {
    source-publication: (string-ascii 64),
    target-publication: (string-ascii 64)
  }
  {
    citation-creation-time: uint,
    citation-context-note: (optional (string-utf8 256)),
    citation-strength-score: uint,
    reference-classification: (string-ascii 32)
  }
)

;; Publication impact and citation analytics
(define-map publication-impact-data
  { publication-identifier: (string-ascii 64) }
  { 
    total-incoming-citations: uint,
    weighted-citation-score: uint,
    calculated-impact-factor: uint
  }
)

;; Comprehensive researcher academic profiles
(define-map researcher-academic-profiles
  { researcher-wallet-address: principal }
  {
    published-works-count: uint,
    received-citations-total: uint,
    academic-reputation-score: uint,
    verified-publications-count: uint,
    main-research-discipline: (optional (string-ascii 64))
  }
)

;; Academic field statistics and analytics
(define-map research-discipline-metrics
  { discipline-identifier: (string-ascii 64) }
  {
    total-published-papers: uint,
    aggregate-citation-count: uint,
    active-researcher-count: uint,
    mean-impact-score: uint
  }
)

;; Token reward system for researchers
(define-map researcher-token-balances
  { researcher-wallet-address: principal }
  { 
    claimable-reward-tokens: uint,
    total-earned-tokens: uint,
    last-reward-claim-time: uint
  }
)

;; Institutional verification authority registry
(define-map authorized-verification-institutions
  { institution-wallet-address: principal }
  { 
    verification-status-active: bool,
    organization-display-name: (string-ascii 128),
    completed-verifications-count: uint
  }
)

;; Multi-author publication collaboration tracking
(define-map publication-authorship-records
  { publication-identifier: (string-ascii 64) }
  {
    contributing-authors-list: (list 10 principal),
    collaboration-model-type: (string-ascii 32)
  }
)

;; INPUT VALIDATION FUNCTIONS

;; Validate publication identifier format and constraints
(define-private (validate-publication-id (publication-id (string-ascii 64)))
  (and
    (> (len publication-id) u0)
    (<= (len publication-id) u64)
    (is-eq (string-to-uint? publication-id) none)
  )
)

;; Validate manuscript title content requirements
(define-private (validate-manuscript-title (title-content (string-ascii 256)))
  (and
    (> (len title-content) u5)
    (<= (len title-content) u256)
  )
)

;; Validate research abstract content requirements
(define-private (validate-research-abstract (abstract-content (string-utf8 1024)))
  (and
    (> (len abstract-content) u50)
    (<= (len abstract-content) u1024)
  )
)

;; Validate academic discipline field identifier
(define-private (validate-research-discipline (discipline-name (string-ascii 64)))
  (and
    (> (len discipline-name) u2)
    (<= (len discipline-name) u64)
  )
)

;; Validate citation impact weight within allowed range
(define-private (validate-citation-weight (weight-score uint))
  (and 
    (>= weight-score minimum-citation-weight) 
    (<= weight-score maximum-citation-weight)
  )
)

;; Validate principal address is not zero address
(define-private (validate-principal-address (wallet-address principal))
  (not (is-eq wallet-address 'SP000000000000000000002Q6VF78))
)

;; Validate optional citation context annotation
(define-private (validate-citation-annotation (annotation-content (optional (string-utf8 256))))
  (match annotation-content
    actual-annotation (> (len actual-annotation) u0)
    true
  )
)

;; Validate DOI format and structure
(define-private (validate-doi-format (doi-input (optional (string-ascii 128))))
  (match doi-input
    actual-doi (and 
                 (> (len actual-doi) u5)
                 (<= (len actual-doi) u128)
                 (is-eq (unwrap! (element-at? actual-doi u0) false) "1")
                 (is-eq (unwrap! (element-at? actual-doi u1) false) "0")
                 (is-eq (unwrap! (element-at? actual-doi u2) false) "."))
    true
  )
)

;; Validate citation classification type
(define-private (validate-citation-classification (citation-type (string-ascii 32)))
  (and
    (> (len citation-type) u0)
    (<= (len citation-type) u32)
  )
)

;; INITIALIZATION HELPER FUNCTIONS

;; Initialize publication impact metrics tracking
(define-private (setup-publication-metrics (publication-id (string-ascii 64)))
  (map-set publication-impact-data
    { publication-identifier: publication-id }
    { 
      total-incoming-citations: u0,
      weighted-citation-score: u0,
      calculated-impact-factor: u0
    }
  )
)

;; Ensure researcher profile exists or create new one
(define-private (initialize-researcher-profile (researcher-address principal))
  (match (map-get? researcher-academic-profiles { researcher-wallet-address: researcher-address })
    existing-profile-data true
    (map-set researcher-academic-profiles
      { researcher-wallet-address: researcher-address }
      {
        published-works-count: u0,
        received-citations-total: u0,
        academic-reputation-score: initial-researcher-reputation,
        verified-publications-count: u0,
        main-research-discipline: none
      }
    )
  )
)

;; Initialize or update discipline tracking metrics
(define-private (setup-discipline-tracking (discipline-name (string-ascii 64)))
  (match (map-get? research-discipline-metrics { discipline-identifier: discipline-name })
    existing-discipline-stats true
    (map-set research-discipline-metrics
      { discipline-identifier: discipline-name }
      {
        total-published-papers: u0,
        aggregate-citation-count: u0,
        active-researcher-count: u0,
        mean-impact-score: u0
      }
    )
  )
)

;; Initialize researcher token reward account
(define-private (create-researcher-token-account (researcher-address principal))
  (match (map-get? researcher-token-balances { researcher-wallet-address: researcher-address })
    existing-token-account true
    (map-set researcher-token-balances
      { researcher-wallet-address: researcher-address }
      { 
        claimable-reward-tokens: u0,
        total-earned-tokens: u0,
        last-reward-claim-time: u0
      }
    )
  )
)

;; CORE PUBLICATION MANAGEMENT

;; Register new academic publication with comprehensive validation
(define-public (register-academic-publication
                (unique-publication-id (string-ascii 64))
                (manuscript-title (string-ascii 256))
                (research-discipline (string-ascii 64))
                (publication-abstract (string-utf8 1024))
                (doi-reference (optional (string-ascii 128))))
  (let
    ((submitting-author tx-sender)
     (existing-publication-check (map-get? academic-publications 
                                   { publication-identifier: unique-publication-id })))
    (begin
      ;; Comprehensive input validation sequence
      (asserts! (validate-publication-id unique-publication-id) ERR-MALFORMED-INPUT-DATA)
      (asserts! (validate-manuscript-title manuscript-title) ERR-MALFORMED-INPUT-DATA)
      (asserts! (validate-research-discipline research-discipline) ERR-MALFORMED-INPUT-DATA)
      (asserts! (validate-research-abstract publication-abstract) ERR-MALFORMED-INPUT-DATA)
      (asserts! (validate-principal-address submitting-author) ERR-MALFORMED-INPUT-DATA)
      (asserts! (validate-doi-format doi-reference) ERR-MALFORMED-INPUT-DATA)
      
      ;; Prevent duplicate publication registration
      (asserts! (is-none existing-publication-check) ERR-DUPLICATE-PUBLICATION)
      
      ;; Initialize researcher profile if needed
      (initialize-researcher-profile submitting-author)
      
      ;; Update researcher publication statistics
      (let ((current-researcher-profile (default-to
                                          { published-works-count: u0, 
                                            received-citations-total: u0, 
                                            academic-reputation-score: initial-researcher-reputation,
                                            verified-publications-count: u0,
                                            main-research-discipline: none }
                                          (map-get? researcher-academic-profiles 
                                            { researcher-wallet-address: submitting-author }))))
        (map-set researcher-academic-profiles
          { researcher-wallet-address: submitting-author }
          (merge current-researcher-profile 
                 { published-works-count: (+ (get published-works-count current-researcher-profile) u1),
                   main-research-discipline: (some research-discipline) }))
      )
      
      ;; Initialize discipline tracking
      (setup-discipline-tracking research-discipline)
      
      ;; Update discipline publication statistics
      (let ((current-discipline-data (default-to
                                       { total-published-papers: u0, 
                                         aggregate-citation-count: u0, 
                                         active-researcher-count: u0,
                                         mean-impact-score: u0 }
                                       (map-get? research-discipline-metrics 
                                         { discipline-identifier: research-discipline }))))
        (map-set research-discipline-metrics
          { discipline-identifier: research-discipline }
          (merge current-discipline-data 
                 { total-published-papers: (+ (get total-published-papers current-discipline-data) u1) }))
      )
      
      ;; Register the academic publication
      (map-set academic-publications
        { publication-identifier: unique-publication-id }
        {
          manuscript-title: manuscript-title,
          primary-author: submitting-author,
          submission-timestamp: block-height,
          research-field: research-discipline,
          publication-abstract: publication-abstract,
          is-institutionally-verified: false,
          digital-object-identifier: doi-reference
        }
      )
      
      ;; Initialize publication metrics tracking
      (setup-publication-metrics unique-publication-id)
      
      ;; Create token reward account
      (create-researcher-token-account submitting-author)
      
      (ok unique-publication-id)
    )
  )
)

;; Create citation relationship between publications
(define-public (create-scholarly-citation
               (citing-publication-id (string-ascii 64))
               (referenced-publication-id (string-ascii 64))
               (citation-context-annotation (optional (string-utf8 256)))
               (citation-impact-weight uint)
               (citation-type-classification (string-ascii 32)))
  (let
    ((citing-publication-data (map-get? academic-publications 
                                { publication-identifier: citing-publication-id }))
     (referenced-publication-data (map-get? academic-publications 
                                    { publication-identifier: referenced-publication-id }))
     (existing-citation-check (map-get? scholarly-citation-links
                                { source-publication: citing-publication-id,
                                  target-publication: referenced-publication-id })))
    (begin
      ;; Validate all citation parameters
      (asserts! (validate-publication-id citing-publication-id) ERR-MALFORMED-INPUT-DATA)
      (asserts! (validate-publication-id referenced-publication-id) ERR-MALFORMED-INPUT-DATA)
      (asserts! (validate-citation-annotation citation-context-annotation) ERR-MALFORMED-INPUT-DATA)
      (asserts! (validate-citation-weight citation-impact-weight) ERR-INVALID-CITATION-WEIGHT)
      (asserts! (validate-citation-classification citation-type-classification) ERR-MALFORMED-INPUT-DATA)
      
      ;; Verify both publications exist in registry
      (asserts! (is-some citing-publication-data) ERR-PUBLICATION-NOT-FOUND)
      (asserts! (is-some referenced-publication-data) ERR-PUBLICATION-NOT-FOUND)
      
      ;; Verify citation authority belongs to citing paper author
      (asserts! (is-eq tx-sender 
                      (get primary-author 
                           (unwrap! citing-publication-data ERR-PUBLICATION-NOT-FOUND))) 
                ERR-UNAUTHORIZED-ACCESS)
      
      ;; Prevent self-citation attempts
      (asserts! (not (is-eq citing-publication-id referenced-publication-id)) 
                ERR-SELF-CITATION-PROHIBITED)
      
      ;; Prevent duplicate citation creation
      (asserts! (is-none existing-citation-check) ERR-CITATION-ALREADY-EXISTS)
      
      ;; Record the citation relationship
      (map-set scholarly-citation-links
        { source-publication: citing-publication-id, 
          target-publication: referenced-publication-id }
        {
          citation-creation-time: block-height,
          citation-context-note: citation-context-annotation,
          citation-strength-score: citation-impact-weight,
          reference-classification: citation-type-classification
        }
      )
      
      ;; Update referenced publication impact metrics
      (let ((current-impact-metrics (default-to 
                                      { total-incoming-citations: u0, 
                                        weighted-citation-score: u0, 
                                        calculated-impact-factor: u0 }
                                      (map-get? publication-impact-data 
                                        { publication-identifier: referenced-publication-id }))))
        (map-set publication-impact-data
          { publication-identifier: referenced-publication-id }
          (merge current-impact-metrics 
                 { total-incoming-citations: (+ (get total-incoming-citations current-impact-metrics) u1),
                   weighted-citation-score: (+ (get weighted-citation-score current-impact-metrics) citation-impact-weight) }))
      )
      
      ;; Update referenced author's academic profile
      (let ((referenced-author-address (get primary-author 
                                            (unwrap! referenced-publication-data ERR-PUBLICATION-NOT-FOUND))))
        (let ((author-academic-profile (default-to
                                         { published-works-count: u0, 
                                           received-citations-total: u0, 
                                           academic-reputation-score: initial-researcher-reputation,
                                           verified-publications-count: u0,
                                           main-research-discipline: none }
                                         (map-get? researcher-academic-profiles 
                                           { researcher-wallet-address: referenced-author-address }))))
          (map-set researcher-academic-profiles
            { researcher-wallet-address: referenced-author-address }
            (merge author-academic-profile 
                   { received-citations-total: (+ (get received-citations-total author-academic-profile) u1),
                     academic-reputation-score: (+ (get academic-reputation-score author-academic-profile) citation-impact-weight) }))
        )
        
        ;; Update discipline citation analytics
        (let ((publication-discipline (get research-field 
                                          (unwrap! referenced-publication-data ERR-PUBLICATION-NOT-FOUND))))
          (let ((discipline-analytics (default-to
                                        { total-published-papers: u0, 
                                          aggregate-citation-count: u0, 
                                          active-researcher-count: u0,
                                          mean-impact-score: u0 }
                                        (map-get? research-discipline-metrics 
                                          { discipline-identifier: publication-discipline }))))
            (map-set research-discipline-metrics
              { discipline-identifier: publication-discipline }
              (merge discipline-analytics 
                     { aggregate-citation-count: (+ (get aggregate-citation-count discipline-analytics) u1) }))
          )
        )
        
        ;; Award citation reward tokens to referenced author
        (let ((author-token-account (default-to
                                      { claimable-reward-tokens: u0,
                                        total-earned-tokens: u0,
                                        last-reward-claim-time: u0 }
                                      (map-get? researcher-token-balances 
                                        { researcher-wallet-address: referenced-author-address }))))
          (map-set researcher-token-balances
            { researcher-wallet-address: referenced-author-address }
            (merge author-token-account 
                   { claimable-reward-tokens: (+ (get claimable-reward-tokens author-token-account) citation-impact-weight),
                     total-earned-tokens: (+ (get total-earned-tokens author-token-account) citation-impact-weight),
                     last-reward-claim-time: block-height }))
        )
      )
      
      (ok true)
    )
  )
)

;; INSTITUTIONAL VERIFICATION SYSTEM

;; Verify publication authenticity through authorized institutions
(define-public (verify-publication-authenticity (target-publication-id (string-ascii 64)))
  (let
    ((target-publication-data (map-get? academic-publications 
                                { publication-identifier: target-publication-id }))
     (verifying-institution-credentials (map-get? authorized-verification-institutions 
                                          { institution-wallet-address: tx-sender })))
    (begin
      ;; Validate publication identifier
      (asserts! (validate-publication-id target-publication-id) ERR-MALFORMED-INPUT-DATA)
      
      ;; Verify publication exists in registry
      (asserts! (is-some target-publication-data) ERR-PUBLICATION-NOT-FOUND)
      
      ;; Verify institutional verification authority
      (asserts! (is-some verifying-institution-credentials) ERR-INSTITUTION-NOT-AUTHORIZED)
      (asserts! (get verification-status-active 
                     (unwrap! verifying-institution-credentials ERR-INSTITUTION-NOT-AUTHORIZED)) 
                ERR-INSTITUTION-NOT-AUTHORIZED)
      
      ;; Update publication verification status
      (map-set academic-publications
        { publication-identifier: target-publication-id }
        (merge (unwrap! target-publication-data ERR-PUBLICATION-NOT-FOUND) 
               { is-institutionally-verified: true })
      )
      
      ;; Award verification bonus to publication author
      (let ((publication-author-address (get primary-author 
                                             (unwrap! target-publication-data ERR-PUBLICATION-NOT-FOUND))))
        (let ((author-academic-profile (default-to
                                         { published-works-count: u0, 
                                           received-citations-total: u0, 
                                           academic-reputation-score: initial-researcher-reputation,
                                           verified-publications-count: u0,
                                           main-research-discipline: none }
                                         (map-get? researcher-academic-profiles 
                                           { researcher-wallet-address: publication-author-address }))))
          (map-set researcher-academic-profiles
            { researcher-wallet-address: publication-author-address }
            (merge author-academic-profile 
                   { academic-reputation-score: (+ (get academic-reputation-score author-academic-profile) institutional-verification-reward),
                     verified-publications-count: (+ (get verified-publications-count author-academic-profile) u1) }))
        )
      )
      
      ;; Update verifying institution statistics
      (let ((institution-stats (unwrap! verifying-institution-credentials ERR-INSTITUTION-NOT-AUTHORIZED)))
        (map-set authorized-verification-institutions
          { institution-wallet-address: tx-sender }
          (merge institution-stats 
                 { completed-verifications-count: (+ (get completed-verifications-count institution-stats) u1) }))
      )
      
      (ok true)
    )
  )
)

;; Grant verification authority to qualified institutions
(define-public (authorize-verification-institution 
               (institution-wallet-address principal)
               (institution-display-name (string-ascii 128)))
  (begin
    ;; Validate institution parameters
    (asserts! (validate-principal-address institution-wallet-address) ERR-MALFORMED-INPUT-DATA)
    (asserts! (> (len institution-display-name) u0) ERR-MALFORMED-INPUT-DATA)
    
    ;; Verify contract owner authorization
    (asserts! (is-eq tx-sender contract-owner) ERR-UNAUTHORIZED-ACCESS)
    
    ;; Prevent duplicate authorization
    (let ((existing-institution-record (map-get? authorized-verification-institutions 
                                         { institution-wallet-address: institution-wallet-address })))
      (asserts! (or (is-none existing-institution-record) 
                    (not (get verification-status-active 
                              (default-to { verification-status-active: false,
                                            organization-display-name: "",
                                            completed-verifications-count: u0 } 
                                          existing-institution-record)))) 
                ERR-DUPLICATE-PUBLICATION)
    )
    
    ;; Grant institutional verification authority
    (map-set authorized-verification-institutions
      { institution-wallet-address: institution-wallet-address }
      { verification-status-active: true,
        organization-display-name: institution-display-name,
        completed-verifications-count: u0 }
    )
    (ok true)
  )
)

;; Revoke institutional verification privileges
(define-public (revoke-institution-verification-authority (institution-wallet-address principal))
  (begin
    ;; Validate institution address
    (asserts! (validate-principal-address institution-wallet-address) ERR-MALFORMED-INPUT-DATA)
    
    ;; Verify contract owner authorization
    (asserts! (is-eq tx-sender contract-owner) ERR-UNAUTHORIZED-ACCESS)
    
    ;; Verify institution exists and is currently active
    (let ((existing-institution-record (map-get? authorized-verification-institutions 
                                         { institution-wallet-address: institution-wallet-address })))
      (asserts! (is-some existing-institution-record) ERR-INSTITUTION-NOT-AUTHORIZED)
      (asserts! (get verification-status-active 
                     (default-to { verification-status-active: false,
                                   organization-display-name: "",
                                   completed-verifications-count: u0 } 
                                 existing-institution-record)) 
                ERR-INSTITUTION-NOT-AUTHORIZED)
    )
    
    ;; Revoke verification authority
    (map-set authorized-verification-institutions
      { institution-wallet-address: institution-wallet-address }
      (merge (unwrap! (map-get? authorized-verification-institutions 
                        { institution-wallet-address: institution-wallet-address }) 
                      ERR-INSTITUTION-NOT-AUTHORIZED)
             { verification-status-active: false })
    )
    (ok true)
  )
)

;; TOKEN REWARD SYSTEM

;; Claim accumulated research impact reward tokens
(define-public (claim-accumulated-research-rewards)
  (let
    ((claiming-researcher-address tx-sender)
     (researcher-token-account (default-to 
                                 { claimable-reward-tokens: u0,
                                   total-earned-tokens: u0,
                                   last-reward-claim-time: u0 }
                                 (map-get? researcher-token-balances 
                                   { researcher-wallet-address: claiming-researcher-address }))))
    (begin
      (asserts! (> (get claimable-reward-tokens researcher-token-account) u0) 
                ERR-INSUFFICIENT-TOKEN-BALANCE)
      
      ;; Reset claimable tokens after successful claim
      (map-set researcher-token-balances
        { researcher-wallet-address: claiming-researcher-address }
        (merge researcher-token-account 
               { claimable-reward-tokens: u0 }))
      
      (ok (get claimable-reward-tokens researcher-token-account))
    )
  )
)

;; COMPREHENSIVE QUERY INTERFACE

;; Retrieve complete publication information
(define-read-only (get-publication-comprehensive-details (publication-id (string-ascii 64)))
  (map-get? academic-publications { publication-identifier: publication-id })
)

;; Get citation relationship detailed information
(define-read-only (get-citation-relationship-details 
                   (citing-publication-id (string-ascii 64)) 
                   (referenced-publication-id (string-ascii 64)))
  (map-get? scholarly-citation-links 
    { source-publication: citing-publication-id, target-publication: referenced-publication-id })
)

;; Get publication impact analytics
(define-read-only (get-publication-impact-analytics (publication-id (string-ascii 64)))
  (default-to 
    { total-incoming-citations: u0, 
      weighted-citation-score: u0, 
      calculated-impact-factor: u0 }
    (map-get? publication-impact-data { publication-identifier: publication-id }))
)

;; Retrieve researcher comprehensive academic profile
(define-read-only (get-researcher-comprehensive-profile (researcher-address principal))
  (default-to 
    { published-works-count: u0, 
      received-citations-total: u0, 
      academic-reputation-score: u0,
      verified-publications-count: u0,
      main-research-discipline: none }
    (map-get? researcher-academic-profiles { researcher-wallet-address: researcher-address })
  )
)

;; Get discipline-specific comprehensive analytics
(define-read-only (get-discipline-comprehensive-analytics (discipline-name (string-ascii 64)))
  (default-to
    { total-published-papers: u0, 
      aggregate-citation-count: u0, 
      active-researcher-count: u0,
      mean-impact-score: u0 }
    (map-get? research-discipline-metrics { discipline-identifier: discipline-name })
  )
)

;; Check researcher's available token reward balance
(define-read-only (get-researcher-token-reward-balance (researcher-address principal))
  (get claimable-reward-tokens 
    (default-to 
      { claimable-reward-tokens: u0,
        total-earned-tokens: u0,
        last-reward-claim-time: u0 }
      (map-get? researcher-token-balances { researcher-wallet-address: researcher-address })))
)

;; Calculate researcher's h-index with enhanced precision
(define-read-only (calculate-researcher-h-index (researcher-address principal))
  (let
    ((researcher-profile-data (map-get? researcher-academic-profiles { researcher-wallet-address: researcher-address })))
    (if (is-some researcher-profile-data)
      (let
        ((total-citations-received (get received-citations-total 
                                       (unwrap! researcher-profile-data (err u0))))
         (total-publications-count (get published-works-count 
                                       (unwrap! researcher-profile-data (err u0)))))
        (if (and (> total-citations-received u0) (> total-publications-count u0))
          (ok (if (> total-citations-received u225) 
                u15
                (if (> total-citations-received u196)
                  u14
                  (if (> total-citations-received u169)
                    u13
                    (if (> total-citations-received u144)
                      u12
                      (if (> total-citations-received u121)
                        u11
                        (if (> total-citations-received u100)
                          u10
                          (if (> total-citations-received u81)
                            u9
                            (if (> total-citations-received u64)
                              u8
                              (if (> total-citations-received u49)
                                u7
                                (if (> total-citations-received u36)
                                  u6
                                  (if (> total-citations-received u25)
                                    u5
                                    (if (> total-citations-received u16)
                                      u4
                                      (if (> total-citations-received u9)
                                        u3
                                        (if (> total-citations-received u4)
                                          u2
                                          (if (> total-citations-received u1)
                                            u1
                                            u0
                                          )
                                        )
                                      )
                                    )
                                  )
                                )
                              )
                            )
                          )
                        )
                      )
                    )
                  )
                )
              ))
          (ok u0)
        )
      )
      (err u0)
    )
  )
)

;; Verify institutional verification status
(define-read-only (check-institution-verification-status (institution-address principal))
  (let
    ((institution-record (map-get? authorized-verification-institutions 
                           { institution-wallet-address: institution-address })))
    (if (is-some institution-record)
      (get verification-status-active (unwrap! institution-record false))
      false
    )
  )
)

;; Calculate researcher's comprehensive academic impact score
(define-read-only (calculate-comprehensive-impact-score (researcher-address principal))
  (let
    ((profile-data (map-get? researcher-academic-profiles { researcher-wallet-address: researcher-address })))
    (if (is-some profile-data)
      (let
        ((reputation-score (get academic-reputation-score (unwrap! profile-data (err u0))))
         (publications-count (get published-works-count (unwrap! profile-data (err u0))))
         (citations-count (get received-citations-total (unwrap! profile-data (err u0))))
         (verified-works-count (get verified-publications-count (unwrap! profile-data (err u0)))))
        (ok (+ reputation-score 
               (* publications-count u5) 
               (* citations-count u2) 
               (* verified-works-count u10)))
      )
      (err u0)
    )
  )
)

;; Advanced citation network analysis with comprehensive metrics
(define-read-only (analyze-comprehensive-citation-network (publication-id (string-ascii 64)))
  (let
    ((publication-data (map-get? academic-publications { publication-identifier: publication-id }))
     (impact-metrics (map-get? publication-impact-data { publication-identifier: publication-id })))
    (if (and (is-some publication-data) (is-some impact-metrics))
      (ok {
        publication-identifier: publication-id,
        manuscript-title: (get manuscript-title (unwrap! publication-data (err u0))),
        primary-author: (get primary-author (unwrap! publication-data (err u0))),
        research-discipline: (get research-field (unwrap! publication-data (err u0))),
        total-citations: (get total-incoming-citations (unwrap! impact-metrics (err u0))),
        weighted-impact-score: (get weighted-citation-score (unwrap! impact-metrics (err u0))),
        is-verified: (get is-institutionally-verified (unwrap! publication-data (err u0)))
      })
      (err u0)
    )
  )
)