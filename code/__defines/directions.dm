//Redefinitions of the diagonal directions so they can be stored in one var without conflicts
#define N_NORTH     2
#define N_SOUTH     4
#define N_EAST      16
#define N_WEST      256
#define N_NORTHEAST 32
#define N_NORTHWEST 512
#define N_SOUTHEAST 64
#define N_SOUTHWEST 1024

#define FIRST_DIR(X) ((X) & -(X))

/// Create directional subtypes for a path to simplify mapping.
#define MAPPING_DIRECTIONAL_HELPERS(path, offset) ##path/directional/north {\
	dir = NORTH; \
	pixel_y = offset; \
} \
##path/directional/south {\
	dir = SOUTH; \
	pixel_y = -offset; \
} \
##path/directional/east {\
	dir = EAST; \
	pixel_x = offset; \
} \
##path/directional/west {\
	dir = WEST; \
	pixel_x = -offset; \
}

/// Use this when each direction needs a distinct offset.
#define MAPPING_DIRECTIONAL_HELPERS_ROBUST(path, n_offset, s_offset, e_offset, w_offset) ##path/directional/north {\
	dir = NORTH; \
	pixel_y = n_offset; \
} \
##path/directional/south {\
	dir = SOUTH; \
	pixel_y = s_offset; \
} \
##path/directional/east {\
	dir = EAST; \
	pixel_x = e_offset; \
} \
##path/directional/west {\
	dir = WEST; \
	pixel_x = w_offset; \
}
