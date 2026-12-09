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
