;; Healthcare Innovation Accelerator - Innovation Pipeline Contract
;; This contract manages the complete healthcare innovation lifecycle from concept to commercialization
;; with transparent project tracking, stakeholder coordination, and regulatory compliance

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u401))
(define-constant ERR-INVALID-DATA (err u400))
(define-constant ERR-PROJECT-EXISTS (err u409))
(define-constant ERR-PROJECT-NOT-FOUND (err u404))
(define-constant ERR-INSUFFICIENT-FUNDS (err u402))
(define-constant ERR-INVALID-PHASE (err u422))
(define-constant ERR-MILESTONE-NOT-READY (err u425))
(define-constant ERR-INVALID-VOTE (err u426))

;; Contract owner and governance
(define-constant CONTRACT-OWNER tx-sender)
(define-constant MIN-VOTE-THRESHOLD u51) ;; 51% majority required

;; Project phases
(define-constant PHASE-IDEATION "ideation")
(define-constant PHASE-DEVELOPMENT "development")
(define-constant PHASE-VALIDATION "validation")
(define-constant PHASE-COMMERCIALIZATION "commercialization")

;; Project categories
(define-constant CATEGORY-MEDICAL-DEVICE "medical-device")
(define-constant CATEGORY-DIGITAL-HEALTH "digital-health")
(define-constant CATEGORY-BIOTECH "biotechnology")
(define-constant CATEGORY-HEALTH-IT "healthcare-it")

;; Innovation project registry
(define-map innovation-projects
    { project-id: uint }
    {
        title: (string-ascii 200),
        description: (string-ascii 500),
        category: (string-ascii 50),
        innovator: principal,
        current-phase: (string-ascii 20),
        funding-target: uint,
        funding-raised: uint,
        created-at: uint,
        updated-at: uint,
        status: (string-ascii 20),
        regulatory-path: (string-ascii 100),
        ip-status: (string-ascii 50),
        market-potential: uint
    }
)

;; Project milestones tracking
(define-map project-milestones
    { project-id: uint, milestone-id: uint }
    {
        title: (string-ascii 200),
        description: (string-ascii 400),
        target-date: uint,
        completion-date: (optional uint),
        deliverables: (string-ascii 300),
        success-criteria: (string-ascii 300),
        assigned-team: (string-ascii 200),
        budget-allocated: uint,
        status: (string-ascii 20),
        evidence-hash: (optional (buff 32))
    }
)

;; Stakeholder management
(define-map project-stakeholders
    { project-id: uint, stakeholder: principal }
    {
        role: (string-ascii 50),
        stake-percentage: uint,
        voting-power: uint,
        contribution-type: (string-ascii 100),
        joined-at: uint,
        active: bool
    }
)

;; Funding rounds and investments
(define-map funding-rounds
    { project-id: uint, round-id: uint }
    {
        round-type: (string-ascii 50),
        target-amount: uint,
        raised-amount: uint,
        investor-count: uint,
        valuation: uint,
        terms: (string-ascii 400),
        start-date: uint,
        end-date: uint,
        status: (string-ascii 20)
    }
)

;; Innovation assessments and scoring
(define-map innovation-assessments
    { project-id: uint, assessment-id: uint }
    {
        assessor: principal,
        technical-feasibility: uint,
        market-viability: uint,
        regulatory-complexity: uint,
        competitive-advantage: uint,
        team-capability: uint,
        overall-score: uint,
        feedback: (string-ascii 500),
        assessed-at: uint
    }
)

;; Regulatory compliance tracking
(define-map regulatory-milestones
    { project-id: uint, regulatory-id: uint }
    {
        regulatory-body: (string-ascii 100),
        requirement-type: (string-ascii 100),
        submission-date: (optional uint),
        approval-date: (optional uint),
        status: (string-ascii 50),
        documentation: (string-ascii 300),
        compliance-score: uint
    }
)

;; Intellectual property management
(define-map ip-portfolio
    { project-id: uint, ip-id: uint }
    {
        ip-type: (string-ascii 50),
        title: (string-ascii 200),
        filing-date: uint,
        status: (string-ascii 50),
        jurisdiction: (string-ascii 50),
        inventor-list: (string-ascii 300),
        protection-scope: (string-ascii 400)
    }
)

;; Partnership and collaboration tracking
(define-map project-partnerships
    { project-id: uint, partner-id: uint }
    {
        partner-organization: (string-ascii 200),
        partnership-type: (string-ascii 100),
        contribution: (string-ascii 300),
        agreement-terms: (string-ascii 400),
        start-date: uint,
        end-date: (optional uint),
        active: bool
    }
)

;; Risk assessment and management
(define-map risk-assessments
    { project-id: uint, risk-id: uint }
    {
        risk-category: (string-ascii 100),
        risk-description: (string-ascii 400),
        probability: uint,
        impact-severity: uint,
        mitigation-strategy: (string-ascii 400),
        risk-owner: principal,
        status: (string-ascii 50),
        identified-at: uint
    }
)

;; Governance voting system
(define-map project-votes
    { project-id: uint, vote-id: uint }
    {
        proposal-type: (string-ascii 100),
        proposal-description: (string-ascii 400),
        voting-deadline: uint,
        votes-for: uint,
        votes-against: uint,
        total-voting-power: uint,
        status: (string-ascii 20),
        executed: bool
    }
)

;; Counter variables for generating unique IDs
(define-data-var next-project-id uint u1)
(define-data-var next-milestone-id uint u1)
(define-data-var next-round-id uint u1)
(define-data-var next-assessment-id uint u1)
(define-data-var next-regulatory-id uint u1)
(define-data-var next-ip-id uint u1)
(define-data-var next-partner-id uint u1)
(define-data-var next-risk-id uint u1)
(define-data-var next-vote-id uint u1)

;; Create new innovation project
(define-public (create-innovation-project
    (title (string-ascii 200))
    (description (string-ascii 500))
    (category (string-ascii 50))
    (funding-target uint)
    (regulatory-path (string-ascii 100))
    (market-potential uint))
    (begin
        (asserts! (> (len title) u0) ERR-INVALID-DATA)
        (asserts! (> funding-target u0) ERR-INVALID-DATA)
        (asserts! (<= market-potential u100) ERR-INVALID-DATA)
        
        (let ((project-id (var-get next-project-id)))
            (map-set innovation-projects
                { project-id: project-id }
                {
                    title: title,
                    description: description,
                    category: category,
                    innovator: tx-sender,
                    current-phase: PHASE-IDEATION,
                    funding-target: funding-target,
                    funding-raised: u0,
                    created-at: block-height,
                    updated-at: block-height,
                    status: "active",
                    regulatory-path: regulatory-path,
                    ip-status: "pending",
                    market-potential: market-potential
                }
            )
            
            ;; Add innovator as primary stakeholder
            (map-set project-stakeholders
                { project-id: project-id, stakeholder: tx-sender }
                {
                    role: "founder",
                    stake-percentage: u100,
                    voting-power: u100,
                    contribution-type: "intellectual-property",
                    joined-at: block-height,
                    active: true
                }
            )
            
            (var-set next-project-id (+ project-id u1))
            (ok project-id)
        )
    )
)

;; Add project milestone
(define-public (add-milestone
    (project-id uint)
    (title (string-ascii 200))
    (description (string-ascii 400))
    (target-date uint)
    (deliverables (string-ascii 300))
    (success-criteria (string-ascii 300))
    (assigned-team (string-ascii 200))
    (budget-allocated uint))
    (begin
        (asserts! (is-authorized-stakeholder project-id tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (is-some (map-get? innovation-projects { project-id: project-id })) ERR-PROJECT-NOT-FOUND)
        
        (let ((milestone-id (var-get next-milestone-id)))
            (map-set project-milestones
                { project-id: project-id, milestone-id: milestone-id }
                {
                    title: title,
                    description: description,
                    target-date: target-date,
                    completion-date: none,
                    deliverables: deliverables,
                    success-criteria: success-criteria,
                    assigned-team: assigned-team,
                    budget-allocated: budget-allocated,
                    status: "planned",
                    evidence-hash: none
                }
            )
            (var-set next-milestone-id (+ milestone-id u1))
            (ok milestone-id)
        )
    )
)

;; Complete milestone with evidence
(define-public (complete-milestone
    (project-id uint)
    (milestone-id uint)
    (evidence-hash (buff 32)))
    (begin
        (asserts! (is-authorized-stakeholder project-id tx-sender) ERR-NOT-AUTHORIZED)
        
        (match (map-get? project-milestones { project-id: project-id, milestone-id: milestone-id })
            milestone-data 
            (begin
                (map-set project-milestones
                    { project-id: project-id, milestone-id: milestone-id }
                    (merge milestone-data {
                        completion-date: (some block-height),
                        status: "completed",
                        evidence-hash: (some evidence-hash)
                    })
                )
                
                ;; Update project phase if major milestone
                (unwrap! (if (is-phase-advancement-milestone milestone-id)
                    (advance-project-phase project-id)
                    (ok true)
                ) ERR-INVALID-DATA)
                
                (ok true)
            )
            ERR-PROJECT-NOT-FOUND
        )
    )
)

;; Create funding round
(define-public (create-funding-round
    (project-id uint)
    (round-type (string-ascii 50))
    (target-amount uint)
    (valuation uint)
    (terms (string-ascii 400))
    (duration-blocks uint))
    (begin
        (asserts! (is-project-owner project-id tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (> target-amount u0) ERR-INVALID-DATA)
        
        (let ((round-id (var-get next-round-id)))
            (map-set funding-rounds
                { project-id: project-id, round-id: round-id }
                {
                    round-type: round-type,
                    target-amount: target-amount,
                    raised-amount: u0,
                    investor-count: u0,
                    valuation: valuation,
                    terms: terms,
                    start-date: block-height,
                    end-date: (+ block-height duration-blocks),
                    status: "active"
                }
            )
            (var-set next-round-id (+ round-id u1))
            (ok round-id)
        )
    )
)

;; Add stakeholder to project
(define-public (add-stakeholder
    (project-id uint)
    (stakeholder principal)
    (role (string-ascii 50))
    (stake-percentage uint)
    (voting-power uint)
    (contribution-type (string-ascii 100)))
    (begin
        (asserts! (is-project-owner project-id tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (<= stake-percentage u100) ERR-INVALID-DATA)
        (asserts! (<= voting-power u100) ERR-INVALID-DATA)
        
        (map-set project-stakeholders
            { project-id: project-id, stakeholder: stakeholder }
            {
                role: role,
                stake-percentage: stake-percentage,
                voting-power: voting-power,
                contribution-type: contribution-type,
                joined-at: block-height,
                active: true
            }
        )
        (ok stakeholder)
    )
)

;; Conduct innovation assessment
(define-public (assess-innovation
    (project-id uint)
    (technical-feasibility uint)
    (market-viability uint)
    (regulatory-complexity uint)
    (competitive-advantage uint)
    (team-capability uint)
    (feedback (string-ascii 500)))
    (begin
        (asserts! (is-some (map-get? innovation-projects { project-id: project-id })) ERR-PROJECT-NOT-FOUND)
        (asserts! (<= technical-feasibility u100) ERR-INVALID-DATA)
        (asserts! (<= market-viability u100) ERR-INVALID-DATA)
        (asserts! (<= regulatory-complexity u100) ERR-INVALID-DATA)
        (asserts! (<= competitive-advantage u100) ERR-INVALID-DATA)
        (asserts! (<= team-capability u100) ERR-INVALID-DATA)
        
        (let (
            (assessment-id (var-get next-assessment-id))
            (overall-score (/ (+
                technical-feasibility
                market-viability
                (- u100 regulatory-complexity)
                competitive-advantage
                team-capability
            ) u5))
        )
            (map-set innovation-assessments
                { project-id: project-id, assessment-id: assessment-id }
                {
                    assessor: tx-sender,
                    technical-feasibility: technical-feasibility,
                    market-viability: market-viability,
                    regulatory-complexity: regulatory-complexity,
                    competitive-advantage: competitive-advantage,
                    team-capability: team-capability,
                    overall-score: overall-score,
                    feedback: feedback,
                    assessed-at: block-height
                }
            )
            (var-set next-assessment-id (+ assessment-id u1))
            (ok assessment-id)
        )
    )
)

;; Add regulatory milestone
(define-public (add-regulatory-milestone
    (project-id uint)
    (regulatory-body (string-ascii 100))
    (requirement-type (string-ascii 100))
    (documentation (string-ascii 300)))
    (begin
        (asserts! (is-authorized-stakeholder project-id tx-sender) ERR-NOT-AUTHORIZED)
        
        (let ((regulatory-id (var-get next-regulatory-id)))
            (map-set regulatory-milestones
                { project-id: project-id, regulatory-id: regulatory-id }
                {
                    regulatory-body: regulatory-body,
                    requirement-type: requirement-type,
                    submission-date: none,
                    approval-date: none,
                    status: "pending",
                    documentation: documentation,
                    compliance-score: u0
                }
            )
            (var-set next-regulatory-id (+ regulatory-id u1))
            (ok regulatory-id)
        )
    )
)

;; Submit regulatory documentation
(define-public (submit-regulatory-documentation
    (project-id uint)
    (regulatory-id uint)
    (compliance-score uint))
    (begin
        (asserts! (is-authorized-stakeholder project-id tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (<= compliance-score u100) ERR-INVALID-DATA)
        
        (match (map-get? regulatory-milestones { project-id: project-id, regulatory-id: regulatory-id })
            regulatory-data 
            (begin
                (map-set regulatory-milestones
                    { project-id: project-id, regulatory-id: regulatory-id }
                    (merge regulatory-data {
                        submission-date: (some block-height),
                        status: "submitted",
                        compliance-score: compliance-score
                    })
                )
                (ok true)
            )
            ERR-PROJECT-NOT-FOUND
        )
    )
)

;; Add intellectual property
(define-public (add-intellectual-property
    (project-id uint)
    (ip-type (string-ascii 50))
    (title (string-ascii 200))
    (jurisdiction (string-ascii 50))
    (inventor-list (string-ascii 300))
    (protection-scope (string-ascii 400)))
    (begin
        (asserts! (is-authorized-stakeholder project-id tx-sender) ERR-NOT-AUTHORIZED)
        
        (let ((ip-id (var-get next-ip-id)))
            (map-set ip-portfolio
                { project-id: project-id, ip-id: ip-id }
                {
                    ip-type: ip-type,
                    title: title,
                    filing-date: block-height,
                    status: "filed",
                    jurisdiction: jurisdiction,
                    inventor-list: inventor-list,
                    protection-scope: protection-scope
                }
            )
            (var-set next-ip-id (+ ip-id u1))
            (ok ip-id)
        )
    )
)

;; Add strategic partnership
(define-public (add-partnership
    (project-id uint)
    (partner-organization (string-ascii 200))
    (partnership-type (string-ascii 100))
    (contribution (string-ascii 300))
    (agreement-terms (string-ascii 400))
    (duration-blocks uint))
    (begin
        (asserts! (is-authorized-stakeholder project-id tx-sender) ERR-NOT-AUTHORIZED)
        
        (let ((partner-id (var-get next-partner-id)))
            (map-set project-partnerships
                { project-id: project-id, partner-id: partner-id }
                {
                    partner-organization: partner-organization,
                    partnership-type: partnership-type,
                    contribution: contribution,
                    agreement-terms: agreement-terms,
                    start-date: block-height,
                    end-date: (some (+ block-height duration-blocks)),
                    active: true
                }
            )
            (var-set next-partner-id (+ partner-id u1))
            (ok partner-id)
        )
    )
)

;; Add risk assessment
(define-public (add-risk-assessment
    (project-id uint)
    (risk-category (string-ascii 100))
    (risk-description (string-ascii 400))
    (probability uint)
    (impact-severity uint)
    (mitigation-strategy (string-ascii 400)))
    (begin
        (asserts! (is-authorized-stakeholder project-id tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (<= probability u100) ERR-INVALID-DATA)
        (asserts! (<= impact-severity u100) ERR-INVALID-DATA)
        
        (let ((risk-id (var-get next-risk-id)))
            (map-set risk-assessments
                { project-id: project-id, risk-id: risk-id }
                {
                    risk-category: risk-category,
                    risk-description: risk-description,
                    probability: probability,
                    impact-severity: impact-severity,
                    mitigation-strategy: mitigation-strategy,
                    risk-owner: tx-sender,
                    status: "identified",
                    identified-at: block-height
                }
            )
            (var-set next-risk-id (+ risk-id u1))
            (ok risk-id)
        )
    )
)

;; Create governance proposal
(define-public (create-governance-proposal
    (project-id uint)
    (proposal-type (string-ascii 100))
    (proposal-description (string-ascii 400))
    (voting-duration-blocks uint))
    (begin
        (asserts! (is-authorized-stakeholder project-id tx-sender) ERR-NOT-AUTHORIZED)
        
        (let ((vote-id (var-get next-vote-id)))
            (map-set project-votes
                { project-id: project-id, vote-id: vote-id }
                {
                    proposal-type: proposal-type,
                    proposal-description: proposal-description,
                    voting-deadline: (+ block-height voting-duration-blocks),
                    votes-for: u0,
                    votes-against: u0,
                    total-voting-power: (get-total-voting-power project-id),
                    status: "active",
                    executed: false
                }
            )
            (var-set next-vote-id (+ vote-id u1))
            (ok vote-id)
        )
    )
)

;; Vote on governance proposal
(define-public (vote-on-proposal
    (project-id uint)
    (vote-id uint)
    (vote-for bool))
    (begin
        (asserts! (is-authorized-stakeholder project-id tx-sender) ERR-NOT-AUTHORIZED)
        
        (match (map-get? project-votes { project-id: project-id, vote-id: vote-id })
            vote-data 
            (begin
                (asserts! (< block-height (get voting-deadline vote-data)) ERR-INVALID-VOTE)
                (asserts! (is-eq (get status vote-data) "active") ERR-INVALID-VOTE)
                
                (let ((voting-power (get-stakeholder-voting-power project-id tx-sender)))
                    (if vote-for
                        (map-set project-votes
                            { project-id: project-id, vote-id: vote-id }
                            (merge vote-data { votes-for: (+ (get votes-for vote-data) voting-power) })
                        )
                        (map-set project-votes
                            { project-id: project-id, vote-id: vote-id }
                            (merge vote-data { votes-against: (+ (get votes-against vote-data) voting-power) })
                        )
                    )
                )
                (ok true)
            )
            ERR-PROJECT-NOT-FOUND
        )
    )
)

;; Advance project to next phase
(define-private (advance-project-phase (project-id uint))
    (match (map-get? innovation-projects { project-id: project-id })
        project-data 
        (begin
            (let ((current-phase (get current-phase project-data)))
                (let ((next-phase 
                    (if (is-eq current-phase PHASE-IDEATION) PHASE-DEVELOPMENT
                    (if (is-eq current-phase PHASE-DEVELOPMENT) PHASE-VALIDATION
                    (if (is-eq current-phase PHASE-VALIDATION) PHASE-COMMERCIALIZATION
                        current-phase)))))
                    (map-set innovation-projects
                        { project-id: project-id }
                        (merge project-data { 
                            current-phase: next-phase,
                            updated-at: block-height
                        })
                    )
                )
            )
            (ok true)
        )
        ERR-PROJECT-NOT-FOUND
    )
)

;; Helper functions
(define-private (is-authorized-stakeholder (project-id uint) (stakeholder principal))
    (is-some (map-get? project-stakeholders { project-id: project-id, stakeholder: stakeholder }))
)

(define-private (is-project-owner (project-id uint) (owner principal))
    (match (map-get? innovation-projects { project-id: project-id })
        project-data (is-eq owner (get innovator project-data))
        false
    )
)

(define-private (get-stakeholder-voting-power (project-id uint) (stakeholder principal))
    (match (map-get? project-stakeholders { project-id: project-id, stakeholder: stakeholder })
        stakeholder-data (get voting-power stakeholder-data)
        u0
    )
)

(define-private (get-total-voting-power (project-id uint))
    ;; Simplified implementation - in real-world, would iterate through all stakeholders
    u100
)

(define-private (is-phase-advancement-milestone (milestone-id uint))
    ;; Simplified logic - certain milestone IDs trigger phase advancement
    (or (is-eq milestone-id u1) (is-eq milestone-id u5) (is-eq milestone-id u10))
)

;; Read-only functions
(define-read-only (get-innovation-project (project-id uint))
    (map-get? innovation-projects { project-id: project-id })
)

(define-read-only (get-project-milestone (project-id uint) (milestone-id uint))
    (map-get? project-milestones { project-id: project-id, milestone-id: milestone-id })
)

(define-read-only (get-project-stakeholder (project-id uint) (stakeholder principal))
    (map-get? project-stakeholders { project-id: project-id, stakeholder: stakeholder })
)

(define-read-only (get-funding-round (project-id uint) (round-id uint))
    (map-get? funding-rounds { project-id: project-id, round-id: round-id })
)

(define-read-only (get-innovation-assessment (project-id uint) (assessment-id uint))
    (map-get? innovation-assessments { project-id: project-id, assessment-id: assessment-id })
)

(define-read-only (get-regulatory-milestone (project-id uint) (regulatory-id uint))
    (map-get? regulatory-milestones { project-id: project-id, regulatory-id: regulatory-id })
)

(define-read-only (get-ip-portfolio-item (project-id uint) (ip-id uint))
    (map-get? ip-portfolio { project-id: project-id, ip-id: ip-id })
)

(define-read-only (get-project-partnership (project-id uint) (partner-id uint))
    (map-get? project-partnerships { project-id: project-id, partner-id: partner-id })
)

(define-read-only (get-risk-assessment (project-id uint) (risk-id uint))
    (map-get? risk-assessments { project-id: project-id, risk-id: risk-id })
)

(define-read-only (get-governance-vote (project-id uint) (vote-id uint))
    (map-get? project-votes { project-id: project-id, vote-id: vote-id })
)

;; Analytics and reporting functions
(define-read-only (calculate-project-success-probability (project-id uint))
    ;; Simplified calculation based on various factors
    (match (map-get? innovation-projects { project-id: project-id })
        project-data 
        (let (
            (funding-ratio (/ (* (get funding-raised project-data) u100) (get funding-target project-data)))
            (market-score (get market-potential project-data))
        )
            (some (/ (+ funding-ratio market-score) u2))
        )
        none
    )
)

(define-read-only (get-project-phase-duration (project-id uint))
    (match (map-get? innovation-projects { project-id: project-id })
        project-data 
        (some (- block-height (get created-at project-data)))
        none
    )
)

