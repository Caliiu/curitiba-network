fx_version 'cerulean'
game 'gta5'
files {
    'data/**/*',
    'xml/*',
    'files/stream/**'
}
-- Veículos
data_file 'HANDLING_FILE'            	'data/**/*handling*.meta'
data_file 'VEHICLE_LAYOUTS_FILE'  	  	'data/**/*vehiclelayouts*.meta'
data_file 'VEHICLE_METADATA_FILE'  		'data/**/*vehicles*.meta'
data_file 'CARCOLS_FILE'          	    'data/**/*carcols*.meta'
data_file "CLIP_SETS_FILE" 				"data/**/clip_sets.xml"
data_file 'VEHICLE_VARIATION_FILE'    	'data/**/*carvariations*.meta'
data_file 'CONTENT_UNLOCKING_META_FILE' 'data/**/*unlocks.meta'
data_file 'PTFXASSETINFO_FILE' 			'data/**/ptfxassetinfo.meta'
-- Mapas
file 'stream/[MAPAS]/grs_rapd_shell_milo_up.ytyp'
file 'stream/[MAPAS]/grs_rapd_shell_milo_garage.ytyp'
file 'stream/[MAPAS]/grs_rapd_shell_milo_eg.ytyp'
file 'stream/[MAPAS]/grs_rapd_props.ytyp'
file 'stream/[MAPAS]/beverly_metadata_019_strm.ytyp'
file 'stream/[MAPAS]/mp_residential.ytyp'
file 'stream/[MAPAS]/logopfprop.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/[MAPAS]/grs_rapd_shell_milo_up.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/[MAPAS]/grs_rapd_shell_milo_garage.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/[MAPAS]/grs_rapd_shell_milo_eg.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/[MAPAS]/grs_rapd_props.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/[MAPAS]/beverly_metadata_019_strm.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/[MAPAS]/mp_residential.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/[MAPAS]/logopfprop.ytyp'
dependency '/assetpacks'