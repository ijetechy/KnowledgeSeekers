;; KnowledgeSeekers
;; An academic research and scholarly achievement smart contract with wisdom-based rewards

(define-non-fungible-token research-certificate uint)
(define-non-fungible-token wisdom-fragment uint)

(define-map research-projects 
    { project-id: uint } 
    { 
        study-title: (string-ascii 50),
        commencement-block: uint,
        max-scholars: uint,
        current-scholars: uint,
        wisdom-allocation: uint,
        academic-fields: (list 10 (string-ascii 20))
    }
)

(define-map scholar-certificates 
    { scholar: principal } 
    { certificates: (list 100 uint) }
)

(define-map scholar-wisdom
    { scholar: principal }
    { 
        total-wisdom: uint,
        applied-wisdom: uint,
        field-expertise: (list 10 uint)
    }
)

(define-map project-scholars
    { project-id: uint }
    { scholars: (list 1000 principal) }
)

(define-map field-enhancers
    { academic-field: (string-ascii 20) }
    { enhancement-factor: uint }
)

(define-data-var certificate-counter uint u0)
(define-data-var project-counter uint u0)

;; Error constants
(define-constant ERR-PERMISSION-RESTRICTED (err u100))
(define-constant ERR-PROJECT-CONCLUDED (err u101))
(define-constant ERR-ALREADY-ENROLLED (err u102))
(define-constant ERR-INSUFFICIENT-WISDOM (err u103))
(define-constant ERR-WISDOM-TRANSFER-FAILED (err u104))
(define-constant ERR-INVALID-PROJECT-PARAMS (err u105))
(define-constant ERR-FIELD-NOT-EXISTS (err u106))
(define-constant ERR-INVALID-FIELD-NAME (err u107))

;; Validation Constants
(define-constant MAX-STUDY-TITLE-LENGTH u50)
(define-constant MAX-SCHOLARS u1000)
(define-constant MAX-WISDOM-ALLOCATION u10000)
(define-constant MAX-ACADEMIC-FIELDS u10)
(define-constant MAX-ENHANCEMENT-FACTOR u5)
(define-constant MAX-FIELD-NAME-LENGTH u20)

;; Administrative Functions

(define-public (establish-field-enhancer 
    (academic-field (string-ascii 20)) 
    (factor uint))
    (begin
        ;; Validate academic-field
        (asserts! 
            (and 
                (> (len academic-field) u0)
                (<= (len academic-field) MAX-FIELD-NAME-LENGTH))
            ERR-INVALID-FIELD-NAME)

        ;; Validate factor
        (asserts! 
            (and 
                (> factor u0)
                (<= factor MAX-ENHANCEMENT-FACTOR))
            ERR-INVALID-PROJECT-PARAMS)

        (try! (validate-research-director))
        (map-set field-enhancers 
            { academic-field: academic-field }
            { enhancement-factor: factor })
        (ok academic-field)))

(define-public (initiate-research-project 
    (study-title (string-ascii 50)) 
    (commencement-block uint) 
    (max-scholars uint) 
    (wisdom-allocation uint)
    (academic-fields (list 10 (string-ascii 20))))
    ;; Input validation
    (begin
        ;; Validate study title length
        (asserts! 
            (and 
                (> (len study-title) u0)
                (<= (len study-title) MAX-STUDY-TITLE-LENGTH))
            ERR-INVALID-PROJECT-PARAMS)

        ;; Validate academic fields
        (asserts! 
            (<= (len academic-fields) MAX-ACADEMIC-FIELDS) 
            ERR-INVALID-PROJECT-PARAMS)

        ;; Validate commencement block (ensure it's a future date)
        (asserts! (> commencement-block block-height) ERR-INVALID-PROJECT-PARAMS)

        ;; Validate max scholars
        (asserts! 
            (and 
                (> max-scholars u0)
                (<= max-scholars MAX-SCHOLARS))
            ERR-INVALID-PROJECT-PARAMS)

        ;; Validate wisdom allocation
        (asserts! 
            (and 
                (> wisdom-allocation u0)
                (<= wisdom-allocation MAX-WISDOM-ALLOCATION))
            ERR-INVALID-PROJECT-PARAMS)

        ;; Proceed with project creation
        (let ((project-id (+ (var-get project-counter) u1)))
            (try! (validate-research-director))
            (map-set research-projects 
                { project-id: project-id }
                {
                    study-title: study-title,
                    commencement-block: commencement-block,
                    max-scholars: max-scholars,
                    current-scholars: u0,
                    wisdom-allocation: wisdom-allocation,
                    academic-fields: academic-fields
                })
            (var-set project-counter project-id)
            (ok project-id))))

(define-public (enroll-in-research (project-id uint))
    (let ((project (unwrap! (map-get? research-projects { project-id: project-id }) (err u404)))
          (current-count (get current-scholars project))
          (max-count (get max-scholars project)))
        
        ;; Check if project is full
        (asserts! (< current-count max-count) ERR-PROJECT-CONCLUDED)
        
        ;; Check if scholar has already enrolled
        (asserts! (has-not-enrolled tx-sender project-id) ERR-ALREADY-ENROLLED)
        
        ;; Mint certificate and calculate field wisdom
        (let ((certificate-id (+ (var-get certificate-counter) u1))
              (wisdom-result (calculate-field-wisdom 
                  tx-sender 
                  (get wisdom-allocation project) 
                  (get academic-fields project))))
            
            ;; Ensure wisdom was transferred successfully
            (unwrap! wisdom-result ERR-WISDOM-TRANSFER-FAILED)
            
            ;; Update certificate counter
            (var-set certificate-counter certificate-id)
            
            ;; Mint NFT certificate
            (try! (nft-mint? research-certificate certificate-id tx-sender))
            
            ;; Update scholar certificates
            (map-set scholar-certificates
                { scholar: tx-sender }
                { certificates: (append-certificate (default-to (list) (get certificates (map-get? scholar-certificates { scholar: tx-sender }))) certificate-id) })
            
            ;; Update project scholars
            (map-set research-projects 
                { project-id: project-id }
                (merge project { current-scholars: (+ current-count u1) }))
            
            (ok certificate-id))))

(define-public (utilize-wisdom (points uint))
    (let ((scholar-info (unwrap! (map-get? scholar-wisdom { scholar: tx-sender }) (err u404)))
          (available-wisdom (- (get total-wisdom scholar-info) (get applied-wisdom scholar-info))))
        
        ;; Check if scholar has enough wisdom
        (asserts! (>= available-wisdom points) ERR-INSUFFICIENT-WISDOM)
        
        ;; Update applied wisdom
        (map-set scholar-wisdom
            { scholar: tx-sender }
            { 
                total-wisdom: (get total-wisdom scholar-info),
                applied-wisdom: (+ (get applied-wisdom scholar-info) points),
                field-expertise: (get field-expertise scholar-info)
            })
        
        (ok points)))

;; Helper Functions

(define-private (validate-research-director)
    (ok (asserts! (is-eq tx-sender contract-caller) ERR-PERMISSION-RESTRICTED)))

(define-private (has-not-enrolled (scholar principal) (project-id uint))
    (is-none (index-of 
        (default-to (list) 
            (get scholars (map-get? project-scholars { project-id: project-id })))
        scholar)))

(define-private (append-certificate (certificates (list 100 uint)) (certificate-id uint))
    (unwrap! (as-max-len? (append certificates certificate-id) u100) certificates))

(define-private (calculate-field-wisdom 
    (scholar principal) 
    (base-wisdom uint)
    (project-fields (list 10 (string-ascii 20))))
    (let ((current-wisdom (default-to 
            { 
                total-wisdom: u0, 
                applied-wisdom: u0, 
                field-expertise: (list) 
            } 
            (map-get? scholar-wisdom { scholar: scholar })))
          (field-bonus (calculate-field-bonus project-fields)))
        
        (map-set scholar-wisdom
            { scholar: scholar }
            {
                total-wisdom: (+ 
                    (get total-wisdom current-wisdom) 
                    (* base-wisdom (+ u1 field-bonus))),
                applied-wisdom: (get applied-wisdom current-wisdom),
                field-expertise: (append-expertise 
                    (get field-expertise current-wisdom) 
                    field-bonus)
            })
        (ok base-wisdom)))

(define-private (calculate-field-bonus (fields (list 10 (string-ascii 20))))
    (fold 
        + 
        (map get-field-boost fields)
        u0))

(define-private (get-field-boost (academic-field (string-ascii 20)))
    (default-to u0 
        (get enhancement-factor 
            (map-get? field-enhancers { academic-field: academic-field }))))

(define-private (append-expertise 
    (expertises (list 10 uint)) 
    (boost uint))
    (unwrap! 
        (as-max-len? 
            (if (is-none (index-of expertises boost))
                (append expertises boost)
                expertises) 
            u10) 
        expertises))

;; Read-Only Functions

(define-read-only (get-scholar-certificates (scholar principal))
    (map-get? scholar-certificates { scholar: scholar }))

(define-read-only (get-scholar-wisdom (scholar principal))
    (map-get? scholar-wisdom { scholar: scholar }))

(define-read-only (get-project-details (project-id uint))
    (map-get? research-projects { project-id: project-id }))

(define-read-only (get-field-enhancer (academic-field (string-ascii 20)))
    (map-get? field-enhancers { academic-field: academic-field }))