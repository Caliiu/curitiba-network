fx_version 'cerulean'
game 'gta5'
lua54 ''

files {

	'common/**/carcols.meta',
	'common/**/carvariations.meta',
	'common/**/dlctext.meta',
	'common/**/handling.meta',
	'common/**/vehicles.meta',
	'common/**/vehiclelayouts.meta',
	'common/**/*.meta'
}

data_file "CLIP_SETS_FILE" 			"common/**/clip_sets.xml"
data_file 'DLCTEXT_FILE' 			'common/**/dlctext.meta'
data_file 'HANDLING_FILE' 			'common/**/handling.meta'
data_file 'VEHICLE_METADATA_FILE'   'common/**/vehicles.meta'
data_file 'CARCOLS_FILE' 			'common/**/carcols.meta'
data_file 'VEHICLE_VARIATION_FILE'  'common/**/carvariations.meta'
data_file 'VEHICLE_LAYOUTS_FILE' 	'common/**/vehiclelayouts.meta'
data_file 'JDM_RIMS_CONTENT_UNLOCKS' 'common/**/jdmrimscontentunlocks.meta'
dependency '/assetpacks'