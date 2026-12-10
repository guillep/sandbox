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
		(oldValue ___owner class == Region and: [oldValue ___owner ~~ object ___owner]) ifTrue: [
			oldValue ___owner decrementLrc.
		].
		slot write: newValue to: object. 
		Processor activeProcess currentDomain: self.
		^ newValue ].
	
	object ___owner class == Region ifFalse: [
		oldValue := slot read: object.
		
		newValue ___owner class == Region ifTrue: [
			newValue ___owner incrementLrc.
		].

		oldValue ___owner class == Region ifTrue: [
			oldValue ___owner decrementLrc.
		].
		slot write: newValue to: object.

		Processor activeProcess currentDomain: self.
		^ newValue
	].

	object ___owner == newValue ___owner
		ifTrue: [
			slot write: newValue to: object. 
			Processor activeProcess currentDomain: self.
			^ newValue ].

	"When toying around, many objects are unmanaged, they have a nil owner.
	This happens with objects that predate the sharing domain or were allocated before.
	For those, we mark them as shallow immutable into the region for now."
	(object ___owner class == Region and: [ newValue ___owner isNil ])
		ifTrue: [ | copy |
			copy := newValue "beShallowImmutable".
			oldValue := slot read: object.
			PROBLEMATICGUYS add: { object . slot. oldValue. newValue }.
			slot write: copy to: object.
			Processor activeProcess currentDomain: self.
			^ copy ].

	"Nope!"
	SharingDomainViolation new
		signal
]
