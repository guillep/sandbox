Extension { #name : 'Object' }

{ #category : '*Domain-Overrides' }
Object >> at: index [

	thisProcess currentDomainIsDefault ifTrue: [ ^ self doAt: index ].
	^ thisProcess currentDomain readArray: self at: index
]

{ #category : '*Domain-Overrides' }
Object >> at: index put: value [

	thisProcess currentDomainIsDefault ifTrue: [ ^ self doAt: index put: value ].
	^ thisProcess currentDomain writeArray: self at: index put: value
]

{ #category : '*Domain-Overrides' }
Object >> shallowCopy [

	thisProcess currentDomainIsDefault ifTrue: [ ^ self doShallowCopy ].
	^ thisProcess currentDomain shallowCopy: self
]
