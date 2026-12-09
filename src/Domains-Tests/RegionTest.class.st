Class {
	#name : 'RegionTest',
	#superclass : 'TestCase',
	#category : 'Domains-Tests',
	#package : 'Domains-Tests'
}

{ #category : 'tests' }
RegionTest >> testNewRegionCannotCloseIfIncomingReferencesRemain [

	| regionLock justAPoint |
	regionLock := RegionLock new.
	justAPoint := Point new.

	self
		should: [ regionLock waitExclusiveAccessAndDo: [ :region | justAPoint setX: region setY: region ] ]
		raise: SharingDomainViolation
]

{ #category : 'tests' }
RegionTest >> testNewRegionClosesIfIncomingReferencesAreRemoved [

	| regionLock justAPoint |
	regionLock := RegionLock new.
	justAPoint := Point new.

	"Now this should succed to close the region"
	regionLock waitExclusiveAccessAndDo: [ :region |
			justAPoint setX: region setY: region.
			justAPoint setX: nil setY: nil ]
]

{ #category : 'tests' }
RegionTest >> testNewRegionIsClosed [

	| r |
	SharingDomain do: [ :d |
		r := Region new.

		self deny: r isOpen
	]
]

{ #category : 'tests' }
RegionTest >> testNewRegionLockHasClosedRegion [

	| regionLock |
	regionLock := RegionLock new.
	regionLock waitExclusiveAccessAndDo: [ :region | self deny: region isOpen ]
]

{ #category : 'tests' }
RegionTest >> testNewRegionWithIncomingReferenceIsOpen [

	| r regionHolder |
	SharingDomain do: [ :d |
		regionHolder := Association new.
		
		r := Region new.
		regionHolder key: r.
		
		self assert: r isOpen
	]
]

{ #category : 'tests' }
RegionTest >> testNewRegionWithLostIncomingReferenceIsClosedAgain [

	| r regionHolder |
	SharingDomain do: [ :d |
		regionHolder := Association new.
		
		r := Region new.
		regionHolder key: r.
		regionHolder key: nil.
		
		self deny: r isOpen
	]
]

{ #category : 'tests' }
RegionTest >> testObjectCreatedInARegionIsOwnedByTheRegion [

	| r regionHolder |
	SharingDomain do: [ :d |
		regionHolder := Association new.
		
		r := Region new.
		regionHolder key: r.
		
		r holdOnto: (r take: Point new).
	
		self assert: r heldObject owner == r
	]
]

{ #category : 'tests' }
RegionTest >> testObjectsCannotBeSharedByRegions [

	| r1 r2 theConflictingObject |
	SharingDomain do: [ :d |
		r1 := Region new.
		r2 := Region new.

		theConflictingObject := Point new.
		r1 take: theConflictingObject.
		
		self should: [ r2 take: theConflictingObject ] raise: SharingDomainViolation
	]
]

{ #category : 'tests' }
RegionTest >> testObjectsFromARegionCannotReferenceLocalObjects [

	| r1 pointFromR1 pointFromTheVoid |
	SharingDomain do: [ :d |
		r1 := Region new.
		pointFromR1 := r1 take: Point new.
	
		pointFromTheVoid := Point new.
	
		self should: [ pointFromR1 setX: pointFromTheVoid setY: pointFromTheVoid. ] raise: SharingDomainViolation
	]
]

{ #category : 'tests' }
RegionTest >> testObjectsFromDifferentRegionsCannotTalkToEachOther [

	| r1 r2 pointFromR1 pointFromR2 |
	SharingDomain do: [ :d |
		r1 := Region new.
		pointFromR1 := r1 take: Point new.
	
		r2 := Region new.
		pointFromR2 := r2 take: Point new.

		self should: [ pointFromR1 setX: pointFromR2 setY: pointFromR2 ] raise: SharingDomainViolation
	]
]

{ #category : 'tests' }
RegionTest >> testObjectsFromRegionsCanReferenceImmutableObjects [

	| r1 pointFromR1 |
	SharingDomain do: [ :d |
		r1 := Region new.
		pointFromR1 := r1 take: Point new.
		pointFromR1 setX: 1 setY: 17.
		
		self assert: pointFromR1 equals: 1@17
	]
]
