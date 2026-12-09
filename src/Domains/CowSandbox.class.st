Class {
	#name : 'CowSandbox',
	#superclass : 'Sandbox',
	#instVars : [
		'objectMap'
	],
	#category : 'Domains',
	#package : 'Domains'
}

{ #category : 'writing' }
CowSandbox >> do: aBlock [

	super do: aBlock.

	objectMap ifNotEmpty: [ CowViolation signal: 'WE HAVE VIOLATIONS: ', objectMap size asString ]
]

{ #category : 'writing' }
CowSandbox >> ensureOurs: anObject [

	(self owns: anObject) ifTrue: [ ^ anObject ].
	^ objectMap at: anObject ifAbsentPut: [ 
		self own: anObject shallowCopy ]
]

{ #category : 'writing' }
CowSandbox >> initialize [

	super initialize.
	objectMap := IdentityDictionary new
]

{ #category : 'writing' }
CowSandbox >> ourObject: anObject [

	"If we own, or we don't have a copy, return the original"

	(self owns: anObject) ifTrue: [ ^ anObject ].
	^ objectMap at: anObject ifAbsent: [ anObject ]
]

{ #category : 'writing' }
CowSandbox >> ourObject: anObject ifAbsentPut: aBlock [

	"If we own, or we don't have a copy, return the original"

	(self owns: anObject) ifTrue: [ ^ anObject ].
	^ objectMap at: anObject ifAbsentPut: aBlock
]

{ #category : 'writing' }
CowSandbox >> readArray: array at: index [

	<nonDomainMediated>	

	| result ours |
	thisProcess currentDomain: nil.

	ours := self ourObject: array.
	result := ours doAt: index.
	
	thisProcess currentDomain: self.
	^ result
]

{ #category : 'writing' }
CowSandbox >> readSlot: aSlot on: anObject [

	<nonDomainMediated>	

	| result ours |
	thisProcess currentDomain: nil.
	
	ours := self ourObject: anObject.
	result := aSlot read: ours.
	
	thisProcess currentDomain: self.
	^ result
]

{ #category : 'writing' }
CowSandbox >> replaceIn: destinationArray from: start to: stop with: replacement startingAt: repStart [

	<nonDomainMediated>	

	| result |
	thisProcess currentDomain: nil.
	
	result := (self ensureOurs: destinationArray) doReplaceFrom: start to: stop with: (self ourObject: replacement) startingAt: repStart.
	
	thisProcess currentDomain: self.
	^ result
]

{ #category : 'writing' }
CowSandbox >> writeArray: array at: index put: value [

	<nonDomainMediated>	

	| result ours |
	thisProcess currentDomain: nil.

	ours := self ensureOurs: array.
	result := ours doAt: index put: value.
	
	thisProcess currentDomain: self.
	^ result
]

{ #category : 'writing' }
CowSandbox >> writeSlot: aSlot on: anObject value: aValue [

	<nonDomainMediated>

	| result ours |
	thisProcess currentDomain: nil.

	ours := self ensureOurs: anObject.
	result := aSlot write: aValue to: ours.
	
	thisProcess currentDomain: self.
	^ result
]
