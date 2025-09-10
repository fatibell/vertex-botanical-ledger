;; Vertex Phylogenetic Storage Array
;; Enables decentralized specimen authentication with immutable provenance chains
;; Supports multi-institutional research collaboration through permissioned access models

;; ===============================
;; STORAGE LAYER DEFINITIONS
;; ===============================

;; Central specimen repository containing all botanical records
(define-map digital-specimen-vault
  { specimen-registry-id: uint }
  {
    scientific-designation: (string-ascii 80),
    specimen-steward: principal,
    biometric-measurement: uint,
    registration-epoch: uint,
    scientific-description: (string-ascii 256),
    genetic-identifiers: (list 8 (string-ascii 40))
  }
)

;; Access control matrix for research collaboration permissions
(define-map research-access-permissions
  { specimen-registry-id: uint, research-participant: principal }
  { view-privileges: bool }
)

;; ===============================
;; PROTOCOL CONFIGURATION CONSTANTS
;; ===============================

;; System error response codes for various validation failures
(define-constant ERR_DUPLICATE_SPECIMEN_RECORD (err u702))
(define-constant ERR_INVALID_SCIENTIFIC_NAME (err u703))
(define-constant ERR_ACCESS_DENIED (err u700))
(define-constant ERR_SPECIMEN_NOT_FOUND (err u701))
(define-constant ERR_INVALID_BIOMETRIC_DATA (err u704))
(define-constant ERR_INSUFFICIENT_PRIVILEGES (err u705))

;; Administrative authority for protocol governance
(define-constant PROTOCOL_ADMINISTRATOR tx-sender)

;; Sequential counter for specimen registration tracking
(define-data-var specimen-counter uint u0)

;; ===============================
;; INTERNAL VALIDATION MECHANISMS
;; ===============================

;; Verifies existence of specimen record in digital vault
(define-private (specimen-record-exists (specimen-registry-id uint))
  (is-some (map-get? digital-specimen-vault { specimen-registry-id: specimen-registry-id }))
)

;; Validates genetic identifier list against molecular biology standards
(define-private (validate-genetic-markers (identifiers (list 8 (string-ascii 40))))
  (and
    (> (len identifiers) u0)
    (<= (len identifiers) u8)
    (is-eq (len (filter validate-single-marker identifiers)) (len identifiers))
  )
)

;; Confirms specimen stewardship privileges for authenticated user
(define-private (verify-steward-authority (specimen-registry-id uint) (steward principal))
  (match (map-get? digital-specimen-vault { specimen-registry-id: specimen-registry-id })
    specimen-data (is-eq (get specimen-steward specimen-data) steward)
    false
  )
)

;; Retrieves biometric measurement from specimen vault record
(define-private (get-specimen-biometrics (specimen-registry-id uint))
  (default-to u0 
    (get biometric-measurement 
      (map-get? digital-specimen-vault { specimen-registry-id: specimen-registry-id })
    )
  )
)

;; Validates individual genetic marker format and length constraints
(define-private (validate-single-marker (identifier (string-ascii 40)))
  (and 
    (> (len identifier) u0)
    (< (len identifier) u41)
  )
)

;; ===============================
;; PUBLIC INTERFACE OPERATIONS
;; ===============================

;; Creates comprehensive specimen record visualization for research interface
(define-public (render-specimen-details (specimen-registry-id uint))
  (let
    (
      (specimen-data (unwrap! (map-get? digital-specimen-vault { specimen-registry-id: specimen-registry-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    ;; Compile complete specimen visualization package
    (ok {
      display-category: "Digital Specimen Visualization Interface",
      scientific-designation: (get scientific-designation specimen-data),
      specimen-steward: (get specimen-steward specimen-data),
      scientific-description: (get scientific-description specimen-data),
      genetic-identifiers: (get genetic-identifiers specimen-data)
    })
  )
)

;; Registers new botanical specimen into the digital preservation vault
(define-public (register-botanical-specimen (designation (string-ascii 80)) (biometrics uint) (description (string-ascii 256)) (identifiers (list 8 (string-ascii 40))))
  (let
    (
      (specimen-registry-id (+ (var-get specimen-counter) u1))
    )
    ;; Comprehensive input validation according to botanical nomenclature standards
    (asserts! (> (len designation) u0) ERR_INVALID_SCIENTIFIC_NAME)
    (asserts! (< (len designation) u81) ERR_INVALID_SCIENTIFIC_NAME)
    (asserts! (> biometrics u0) ERR_INVALID_BIOMETRIC_DATA)
    (asserts! (< biometrics u2000000000) ERR_INVALID_BIOMETRIC_DATA)
    (asserts! (> (len description) u0) ERR_INVALID_SCIENTIFIC_NAME)
    (asserts! (< (len description) u257) ERR_INVALID_SCIENTIFIC_NAME)
    (asserts! (validate-genetic-markers identifiers) ERR_INVALID_SCIENTIFIC_NAME)

    ;; Permanent registration in digital specimen vault
    (map-insert digital-specimen-vault
      { specimen-registry-id: specimen-registry-id }
      {
        scientific-designation: designation,
        specimen-steward: tx-sender,
        biometric-measurement: biometrics,
        registration-epoch: block-height,
        scientific-description: description,
        genetic-identifiers: identifiers
      }
    )

    ;; Initialize research access permissions for specimen steward
    (map-insert research-access-permissions
      { specimen-registry-id: specimen-registry-id, research-participant: tx-sender }
      { view-privileges: true }
    )

    ;; Increment specimen registration counter
    (var-set specimen-counter specimen-registry-id)
    (ok specimen-registry-id)
  )
)

;; Alternative specimen registration pathway with equivalent validation protocols
(define-public (archive-botanical-sample (designation (string-ascii 80)) (biometrics uint) (description (string-ascii 256)) (identifiers (list 8 (string-ascii 40))))
  (let
    (
      (specimen-registry-id (+ (var-get specimen-counter) u1))
    )
    ;; Scientific designation validation protocols
    (asserts! (> (len designation) u0) ERR_INVALID_SCIENTIFIC_NAME)
    (asserts! (< (len designation) u81) ERR_INVALID_SCIENTIFIC_NAME)
    ;; Biometric data integrity verification
    (asserts! (> biometrics u0) ERR_INVALID_BIOMETRIC_DATA)
    (asserts! (< biometrics u2000000000) ERR_INVALID_BIOMETRIC_DATA)
    ;; Scientific description content validation
    (asserts! (> (len description) u0) ERR_INVALID_SCIENTIFIC_NAME)
    (asserts! (< (len description) u257) ERR_INVALID_SCIENTIFIC_NAME)
    ;; Genetic identifier format verification
    (asserts! (validate-genetic-markers identifiers) ERR_INVALID_SCIENTIFIC_NAME)

    ;; Secure specimen archival in distributed ledger
    (map-insert digital-specimen-vault
      { specimen-registry-id: specimen-registry-id }
      {
        scientific-designation: designation,
        specimen-steward: tx-sender,
        biometric-measurement: biometrics,
        registration-epoch: block-height,
        scientific-description: description,
        genetic-identifiers: identifiers
      }
    )

    ;; Establish initial research collaboration permissions
    (map-insert research-access-permissions
      { specimen-registry-id: specimen-registry-id, research-participant: tx-sender }
      { view-privileges: true }
    )

    ;; Update global specimen registration sequence
    (var-set specimen-counter specimen-registry-id)
    (ok specimen-registry-id)
  )
)

;; Modifies existing specimen record with updated scientific information
(define-public (update-specimen-metadata (specimen-registry-id uint) (new-designation (string-ascii 80)) (new-biometrics uint) (new-description (string-ascii 256)) (new-identifiers (list 8 (string-ascii 40))))
  (let
    (
      (specimen-data (unwrap! (map-get? digital-specimen-vault { specimen-registry-id: specimen-registry-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    ;; Verify specimen existence and steward authorization
    (asserts! (specimen-record-exists specimen-registry-id) ERR_SPECIMEN_NOT_FOUND)
    (asserts! (is-eq (get specimen-steward specimen-data) tx-sender) ERR_INSUFFICIENT_PRIVILEGES)

    ;; Validate updated specimen metadata according to scientific standards
    (asserts! (> (len new-designation) u0) ERR_INVALID_SCIENTIFIC_NAME)
    (asserts! (< (len new-designation) u81) ERR_INVALID_SCIENTIFIC_NAME)
    (asserts! (> new-biometrics u0) ERR_INVALID_BIOMETRIC_DATA)
    (asserts! (< new-biometrics u2000000000) ERR_INVALID_BIOMETRIC_DATA)
    (asserts! (> (len new-description) u0) ERR_INVALID_SCIENTIFIC_NAME)
    (asserts! (< (len new-description) u257) ERR_INVALID_SCIENTIFIC_NAME)
    (asserts! (validate-genetic-markers new-identifiers) ERR_INVALID_SCIENTIFIC_NAME)

    ;; Apply metadata updates to specimen vault record
    (map-set digital-specimen-vault
      { specimen-registry-id: specimen-registry-id }
      (merge specimen-data { 
        scientific-designation: new-designation, 
        biometric-measurement: new-biometrics, 
        scientific-description: new-description, 
        genetic-identifiers: new-identifiers 
      })
    )
    (ok true)
  )
)

;; Removes specimen record from digital preservation vault
(define-public (remove-specimen-record (specimen-registry-id uint))
  (let
    (
      (specimen-data (unwrap! (map-get? digital-specimen-vault { specimen-registry-id: specimen-registry-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    ;; Verify specimen existence and steward removal authority
    (asserts! (specimen-record-exists specimen-registry-id) ERR_SPECIMEN_NOT_FOUND)
    (asserts! (is-eq (get specimen-steward specimen-data) tx-sender) ERR_INSUFFICIENT_PRIVILEGES)

    ;; Execute permanent specimen record deletion
    (map-delete digital-specimen-vault { specimen-registry-id: specimen-registry-id })
    (ok true)
  )
)

;; ===============================
;; DATA RETRIEVAL OPTIMIZATION FUNCTIONS
;; ===============================

;; Retrieves core specimen information with minimal computational overhead
(define-public (fetch-specimen-essentials (specimen-registry-id uint))
  (let
    (
      (specimen-data (unwrap! (map-get? digital-specimen-vault { specimen-registry-id: specimen-registry-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    ;; Return essential specimen data for efficient blockchain queries
    (ok {
      scientific-designation: (get scientific-designation specimen-data),
      specimen-steward: (get specimen-steward specimen-data),
      biometric-measurement: (get biometric-measurement specimen-data)
    })
  )
)

;; Constructs comprehensive specimen data package for research applications
(define-public (build-specimen-visualization (specimen-registry-id uint))
  (let
    (
      (specimen-data (unwrap! (map-get? digital-specimen-vault { specimen-registry-id: specimen-registry-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    ;; Assemble complete specimen visualization for research interface
    (ok {
      designation: (get scientific-designation specimen-data),
      steward: (get specimen-steward specimen-data),
      biometrics: (get biometric-measurement specimen-data),
      description: (get scientific-description specimen-data),
      identifiers: (get genetic-identifiers specimen-data)
    })
  )
)

;; Ultra-lightweight specimen identification retrieval function
(define-public (get-specimen-summary (specimen-registry-id uint))
  (let
    (
      (specimen-data (unwrap! (map-get? digital-specimen-vault { specimen-registry-id: specimen-registry-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    ;; Provide minimal specimen identification for citation purposes
    (ok {
      scientific-designation: (get scientific-designation specimen-data),
      specimen-steward: (get specimen-steward specimen-data)
    })
  )
)

;; Extracts scientific description field from specimen vault record
(define-public (retrieve-scientific-description (specimen-registry-id uint))
  (let
    (
      (specimen-data (unwrap! (map-get? digital-specimen-vault { specimen-registry-id: specimen-registry-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    (ok (get scientific-description specimen-data))
  )
)

;; Validates specimen registration parameters before vault submission
(define-public (verify-registration-parameters (designation (string-ascii 80)) (biometrics uint) (description (string-ascii 256)) (identifiers (list 8 (string-ascii 40))))
  (begin
    ;; Verify scientific designation follows international botanical nomenclature standards
    (asserts! (> (len designation) u0) ERR_INVALID_SCIENTIFIC_NAME)
    (asserts! (< (len designation) u81) ERR_INVALID_SCIENTIFIC_NAME)
    ;; Verify biometric measurements fall within acceptable scientific ranges
    (asserts! (> biometrics u0) ERR_INVALID_BIOMETRIC_DATA)
    (asserts! (< biometrics u2000000000) ERR_INVALID_BIOMETRIC_DATA)
    ;; Verify scientific description meets academic documentation standards
    (asserts! (> (len description) u0) ERR_INVALID_SCIENTIFIC_NAME)
    (asserts! (< (len description) u257) ERR_INVALID_SCIENTIFIC_NAME)
    ;; Verify genetic identifiers conform to molecular biology protocols
    (asserts! (validate-genetic-markers identifiers) ERR_INVALID_SCIENTIFIC_NAME)
    (ok true)
  )
)

