extends RefCounted
class_name LuthadelStreetLayout

## Plano fijo de la calle de Luthadel. Las parcelas no se generan al azar: la geometría
## de cada edificio varía por semilla, pero calles, huellas y separaciones son constantes.
## Parcelas 1-9: PR177. Parcelas 10-21: ampliación de 001.

const STREET_NORTH_Z := 24.0
const STREET_SOUTH_Z := -118.0
const STREET_LENGTH := STREET_NORTH_Z - STREET_SOUTH_Z
const STREET_CENTER_Z := (STREET_NORTH_Z + STREET_SOUTH_Z) * 0.5
const STREET_WIDTH := 20.0


## Convención: el frente (width) corre a lo largo de Z y el fondo (depth) a lo largo de X.
static func building_specs() -> Array[Dictionary]:
	return [
		{"id": "Old_Stone_House_A", "position": Vector3(-14.05, 0.0, -4.7), "rotation_y": -PI * 0.5, "width": 9.3, "depth": 10.6, "floors": 3, "floor_height": 3.15, "family": "gothic_residential", "style": "old_stone", "roof": "gable", "seed": 177101},
		{"id": "Old_Stone_House_B", "position": Vector3(-14.65, 0.0, -17.4), "rotation_y": -PI * 0.5, "width": 9.6, "depth": 11.8, "floors": 4, "floor_height": 3.05, "family": "gothic_residential", "style": "old_stone", "roof": "mansard", "seed": 177102},
		{"id": "Merchant_House_C", "position": Vector3(-13.95, 0.0, -30.0), "rotation_y": -PI * 0.5, "width": 9.2, "depth": 10.4, "floors": 3, "floor_height": 3.25, "family": "commercial", "style": "old_stone", "roof": "gable", "market_sign": true, "seed": 177103},
		{"id": "Watchman_House_D", "position": Vector3(-15.0, 0.0, -48.0), "rotation_y": -PI * 0.5, "width": 10.4, "depth": 12.5, "floors": 4, "floor_height": 3.20, "family": "gothic_residential", "style": "old_stone", "roof": "gable", "seed": 177104},
		{"id": "Narrow_House_E", "position": Vector3(13.85, 0.0, -5.0), "rotation_y": PI * 0.5, "width": 8.6, "depth": 10.2, "floors": 3, "floor_height": 3.0, "family": "gothic_residential", "style": "old_stone", "roof": "mansard", "seed": 177201},
		{"id": "Ironmongers_Shop_F", "position": Vector3(14.45, 0.0, -17.3), "rotation_y": PI * 0.5, "width": 9.2, "depth": 11.4, "floors": 3, "floor_height": 3.20, "family": "commercial", "style": "old_stone", "roof": "gable", "market_sign": true, "seed": 177202},
		{"id": "Civic_Residence_G", "position": Vector3(14.85, 0.0, -29.8), "rotation_y": PI * 0.5, "width": 9.6, "depth": 12.2, "floors": 4, "floor_height": 3.35, "family": "civic", "style": "light_stone", "roof": "mansard", "brick_base": false, "seed": 177203},
		{"id": "Brick_Workshop_H", "position": Vector3(15.25, 0.0, -43.2), "rotation_y": PI * 0.5, "width": 10.0, "depth": 13.0, "floors": 3, "floor_height": 3.50, "family": "industrial", "style": "red_brick", "roof": "gable", "brick_base": false, "seed": 177204},
		{"id": "Warehouse_I", "position": Vector3(15.5, 0.0, -57.0), "rotation_y": PI * 0.5, "width": 10.5, "depth": 13.5, "floors": 3, "floor_height": 3.30, "family": "industrial", "style": "red_brick", "roof": "flat", "brick_base": false, "seed": 177205},
		{"id": "Stone_Merchant_J", "position": Vector3(-14.2, 0.0, 5.5), "rotation_y": -PI * 0.5, "width": 9.0, "depth": 10.4, "floors": 3, "floor_height": 3.15, "family": "gothic_residential", "style": "old_stone", "roof": "gable", "seed": 177301},
		{"id": "Vintners_House_K", "position": Vector3(-14.4, 0.0, 16.0), "rotation_y": -PI * 0.5, "width": 9.4, "depth": 11.0, "floors": 4, "floor_height": 3.05, "family": "commercial", "style": "old_stone", "roof": "mansard", "market_sign": true, "seed": 177302},
		{"id": "Old_Stone_House_L", "position": Vector3(-14.5, 0.0, -60.5), "rotation_y": -PI * 0.5, "width": 9.4, "depth": 10.8, "floors": 3, "floor_height": 3.20, "family": "gothic_residential", "style": "old_stone", "roof": "gable", "seed": 177401},
		{"id": "Civic_Lodge_P", "position": Vector3(-14.6, 0.0, -74.0), "rotation_y": -PI * 0.5, "width": 9.8, "depth": 11.6, "floors": 4, "floor_height": 3.10, "family": "civic", "style": "light_stone", "roof": "mansard", "brick_base": false, "seed": 177402},
		{"id": "Old_Stone_House_Q", "position": Vector3(-14.1, 0.0, -86.5), "rotation_y": -PI * 0.5, "width": 10.2, "depth": 12.0, "floors": 3, "floor_height": 3.30, "family": "gothic_residential", "style": "old_stone", "roof": "gable", "seed": 177403},
		{"id": "Chandlers_Shop_R", "position": Vector3(-14.3, 0.0, -99.5), "rotation_y": -PI * 0.5, "width": 9.6, "depth": 10.6, "floors": 3, "floor_height": 3.20, "family": "commercial", "style": "old_stone", "roof": "gable", "market_sign": true, "seed": 177404},
		{"id": "Narrow_House_M", "position": Vector3(14.4, 0.0, 6.0), "rotation_y": PI * 0.5, "width": 9.0, "depth": 10.2, "floors": 3, "floor_height": 3.00, "family": "gothic_residential", "style": "old_stone", "roof": "mansard", "seed": 177501},
		{"id": "Brick_Tannery_N", "position": Vector3(14.9, 0.0, 16.6), "rotation_y": PI * 0.5, "width": 9.6, "depth": 11.2, "floors": 3, "floor_height": 3.20, "family": "industrial", "style": "red_brick", "roof": "gable", "brick_base": false, "seed": 177502},
		{"id": "Watchmakers_House_S", "position": Vector3(14.5, 0.0, -69.5), "rotation_y": PI * 0.5, "width": 9.6, "depth": 11.4, "floors": 3, "floor_height": 3.25, "family": "gothic_residential", "style": "old_stone", "roof": "gable", "seed": 177503},
		{"id": "Civic_Guildhall_T", "position": Vector3(14.6, 0.0, -81.8), "rotation_y": PI * 0.5, "width": 10.0, "depth": 12.0, "floors": 4, "floor_height": 3.20, "family": "civic", "style": "light_stone", "roof": "mansard", "brick_base": false, "seed": 177504},
		{"id": "Foundry_Store_U", "position": Vector3(15.0, 0.0, -95.0), "rotation_y": PI * 0.5, "width": 9.4, "depth": 11.0, "floors": 3, "floor_height": 3.20, "family": "industrial", "style": "red_brick", "roof": "flat", "brick_base": false, "seed": 177505},
		{"id": "Dye_Merchants_V", "position": Vector3(14.8, 0.0, -108.5), "rotation_y": PI * 0.5, "width": 9.8, "depth": 12.4, "floors": 3, "floor_height": 3.30, "family": "commercial", "style": "old_stone", "roof": "gable", "market_sign": true, "seed": 177506}
	]
