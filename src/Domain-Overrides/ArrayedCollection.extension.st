Extension { #name : 'ArrayedCollection' }

{ #category : '*Domain-Overrides' }
ArrayedCollection class >> new: sizeRequested [

	thisProcess currentDomainIsDefault ifTrue: [ ^ self doBasicNew: sizeRequested ].
	^ thisProcess currentDomain allocateClass: self size: sizeRequested
]
