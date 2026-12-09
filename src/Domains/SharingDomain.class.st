Class {
	#name : 'SharingDomain',
	#superclass : 'Sandbox',
	#classVars : [
		'OwnershipDictionary'
	],
	#category : 'Domains',
	#package : 'Domains'
}

{ #category : 'class initialization' }
SharingDomain class >> initialize [

	OwnershipDictionary := WeakIdentityKeyDictionary new
]

{ #category : 'as yet unclassified' }
SharingDomain class >> ownerOf: anObject [
	
	"Deeply immutable objects have no owner, they are shared and safe to use"
	self isReadOnlyObject ifTrue: [ ^ nil ].
	
	^ OwnershipDictionary
		at: anObject
		ifAbsent: [ 
			"If we don't have it, it means the object was allocated outside of a sharing domain, or it predates its existance"
			nil ].
]

{ #category : 'as yet unclassified' }
SharingDomain class >> setOwnerOf: object to: owner [
	
	OwnershipDictionary at: object put: owner
]

{ #category : 'writing' }
SharingDomain >> newProcess: aClosure [

	<nonDomainMediated>
	| newInstance |
	
	Processor activeProcess currentDomain: nil.
	newInstance := [ thisProcess currentDomain: SharingDomain new. aClosure value ] basicNewProcess.
	
	self own: newInstance.
	
	Processor activeProcess currentDomain: self.
	^ newInstance
]

{ #category : 'writing' }
SharingDomain >> own: newInstance [

	SharingDomain setOwnerOf: newInstance to: self
]

{ #category : 'writing' }
SharingDomain >> writeSlot: slot on: object value: newValue [

	<nonDomainMediated>
	
	| oldValue |
	
	Processor activeProcess currentDomain: nil.
	
	"We assume this is deep immutability. cross fingers"
	newValue isReadOnlyObject ifTrue: [
		oldValue := slot read: object.
		oldValue owner class == Region ifTrue: [
			oldValue owner decrementLrc.
		].
		slot write: newValue to: object. 
		Processor activeProcess currentDomain: self.
		^ newValue ].
	
	object owner class == Region ifFalse: [
		oldValue := slot read: object.
		
		newValue owner class == Region ifTrue: [
			newValue owner incrementLrc.
		].

		oldValue owner class == Region ifTrue: [
			oldValue owner decrementLrc.
		].
		slot write: newValue to: object.

		Processor activeProcess currentDomain: self.
		^ newValue
	].

	object owner == newValue owner
		ifTrue: [ slot write: newValue to: object. 
			Processor activeProcess currentDomain: self.
			^ newValue ].

	"Nope!"
	SharingDomainViolation new
		signal
]
