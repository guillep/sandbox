Class {
	#name : 'RegionLock',
	#superclass : 'Object',
	#instVars : [
		'region',
		'mutex'
	],
	#category : 'Domains',
	#package : 'Domains'
}

{ #category : 'initialization' }
RegionLock >> initialize [

	super initialize.
	region := Region new.
	
	"This reference is safe, protected by the mutex"
	region decrementLrc.
	
	mutex := Semaphore forMutualExclusion
]

{ #category : 'enumerating' }
RegionLock >> waitExclusiveAccessAndDo: aClosure [

	| result |
	mutex critical: [ 
		SharingDomain do: [ :d |
			result := aClosure value: region.			
		].
		region isOpen ifTrue: [ SharingDomainViolation  signal ].
		result owner class == Region ifTrue: [ SharingDomainViolation signal ].
	].
	^ result
]
