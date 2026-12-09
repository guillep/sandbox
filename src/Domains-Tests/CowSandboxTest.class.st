Class {
	#name : 'CowSandboxTest',
	#superclass : 'TestCase',
	#category : 'Domains-Tests',
	#package : 'Domains-Tests'
}

{ #category : 'tests' }
CowSandboxTest >> testArrayRead [

	| theSandbox a |
	a := Array new: 1.
	self should: [CowSandbox do: [ :sb |
			theSandbox := sb.
			a at: 1 put: 7 ]] raise: CowViolation.

	self assert: (a at: 1) isNil.
	self assert: ((theSandbox ourObject: a) at: 1) equals: 7
]
