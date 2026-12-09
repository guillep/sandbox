Class {
	#name : 'Region',
	#superclass : 'Object',
	#instVars : [
		'lrc'
	],
	#category : 'Domains',
	#package : 'Domains'
}

{ #category : 'initialization' }
Region >> decrementLrc [

	lrc := lrc - 1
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
]

{ #category : 'initialization' }
Region >> isOpen [

	^ lrc = 1
]
