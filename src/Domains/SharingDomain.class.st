Class {
	#name : 'SharingDomain',
	#superclass : 'Sandbox',
	#category : 'Domains',
	#package : 'Domains'
}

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
SharingDomain >> writeSlot: slot on: object value: newValue [

	<nonDomainMediated>
	
	| oldValue |
	object owner class == Region ifFalse: [
		oldValue := slot read: object.
		
		newValue owner class == Region ifTrue: [
			newValue owner incrementLrc.
		].

		oldValue owner class == Region ifTrue: [
			oldValue owner decrementLrc.
		].
		slot write: newValue to: object.
		^ newValue
	].

	"We assume this is deep immutability. cross fingers"
	newValue isReadOnlyObject
		ifTrue: [ slot write: newValue to: object. ^ newValue ].

	object owner == newValue owner
		ifTrue: [ slot write: newValue to: object. ^ newValue ].

	"Nope!"
	Processor activeProcess popScope.
	SandboxViolation new
		object: object;
		slot: slot;
		signal
]
