"
Please describe the package using the class comment of the included manifest class. The manifest class also includes other additional metadata for the package. These meta data are used by other tools such as the SmalllintManifestChecker and the critics Browser
"
Class {
	#name : 'ManifestDomainsTests',
	#superclass : 'PackageManifest',
	#category : 'Domains-Tests-Manifest',
	#package : 'Domains-Tests',
	#tag : 'Manifest'
}

{ #category : 'code-critics' }
ManifestDomainsTests class >> ruleReCollectionAtCollectionSizeRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGPackageDefinition #(#'Domains-Tests')) #'2026-12-08T17:17:53.949227+01:00') )
]
