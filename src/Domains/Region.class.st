Class {
	#name : 'Region',
	#superclass : 'SharingDomain',
	#instVars : [
		'lrc',
		'holder'
	],
	#category : 'Domains',
	#package : 'Domains'
}

{ #category : 'initialization' }
Region >> decrementLrc [

	self haltIf: [ lrc = 0 ].
	lrc := lrc - 1
]

{ #category : 'initialization' }
Region >> heldObject [

	^ holder key
]

{ #category : 'initialization' }
Region >> holdOnto: anObject [

	holder key: anObject.
	^ anObject
]

{ #category : 'initialization' }
Region >> incrementLrc [

	lrc := lrc + 1
]

{ #category : 'initialization' }
Region >> initialize [

	super initialize.
	
	"This guy is pointed by the bridge. Or GC'd and dies"
	lrc := 1.
	holder := Association new.
	
	SharingDomain setOwnerOf: self to: self
]

{ #category : 'initialization' }
Region >> isOpen [

	^ lrc > 1
]

{ #category : 'as yet unclassified' }
Region >> take: anObject [

	"Gain ownership on the argument"	

	"But only if it does not belong to a region.
	We don't steal from other regions"
	anObject ___owner class == Region
		ifTrue: [ SharingDomainViolation signal ].

	SharingDomain setOwnerOf: anObject to: self.
	^ anObject
]
