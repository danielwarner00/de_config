-- goal: wrap libdw
-- source buffers have a buffer-scoped variable that holds the map to the instrutions
-- disassembly buffers have a buffer-scoped variable that hold the map to the source
-- when opening a split from a source buffer, generate the instruction map

-- OLD IDEA DON'T DO THIS
-- map is a map from a buffer id to map of lines to a table { file: string, address: number?, line:
-- number? } where exactly one of address and line is not nil
-- so map[bufferid][line].file is the path the file that that buffers line maps to

-- maybe a better representation the full contents of the binary in a map
-- so for every binary, have a map for each source to the instruction, and have a map for each
-- instruction to the source


--[[
InstructionMap = {
    <line: number> = { path: string, line: number },
    ...
}
map[path to binary: string] = {
    sourceMaps: {
        <source file: string> = InstructionMap,
        ...
    }
    binaryMap: InstructionMap
}
--]]
local map = {}

local M = {}

local ffi = require("ffi")
ffi.cdef[[
typedef enum
  {
    DWARF_C_READ,
    DWARF_C_RDWR,
    DWARF_C_WRITE,
  }
Dwarf_Cmd;

typedef enum
  {
    DWARF_T_AUTO    = 0,
    DWARF_T_GNU_LTO = 16,
    DWARF_T_DWO     = 32,
    DWARF_T_PLAIN   = 64,
  }
Dwarf_Type;

enum
{
  DWARF_CB_OK = 0,
  DWARF_CB_ABORT
};

enum
  {
    DW_TAG_invalid = 0
  };

typedef uint64_t Dwarf_Off; // MODIFIED

typedef uint64_t Dwarf_Addr; // MODIFIED


typedef uint64_t Dwarf_Word; // MODIFIED
typedef int64_t Dwarf_Sword; // MODIFIED

typedef uint16_t Dwarf_Half; // MODIFIED

typedef struct Dwarf_Abbrev Dwarf_Abbrev;

/* Returned to show the last DIE has be returned.  */
// #define DWARF_END_ABBREV ((Dwarf_Abbrev *) -1l) // TODO CONSIDER

/* Source code line information for CU.  */
typedef struct Dwarf_Lines_s Dwarf_Lines;

/* One source code line information.  */
typedef struct Dwarf_Line_s Dwarf_Line;

/* Source file information.  */
typedef struct Dwarf_Files_s Dwarf_Files;

/* One address range record.  */
typedef struct Dwarf_Arange_s Dwarf_Arange;

/* Address ranges of a file.  */
typedef struct Dwarf_Aranges_s Dwarf_Aranges;

struct Dwarf_CU;
typedef struct Dwarf_CU Dwarf_CU;

typedef struct Dwarf_Macro_s Dwarf_Macro;

typedef struct
{
  unsigned int code;
  unsigned int form;
  unsigned char *valp;
  struct Dwarf_CU *cu;
} Dwarf_Attribute;

typedef struct
{
  Dwarf_Word length;
  unsigned char *data;
} Dwarf_Block;


typedef struct
{
  void *addr;
  struct Dwarf_CU *cu;
  Dwarf_Abbrev *abbrev;
  long int padding__;
} Dwarf_Die;

// #define DWARF_END_DIE ((Dwarf_Die *) -1l) // TODO CONSIDER

typedef struct
{
  Dwarf_Off cu_offset;
  Dwarf_Off die_offset;
  const char *name;
} Dwarf_Global;

typedef struct
{
  uint8_t atom;
  Dwarf_Word number;
  Dwarf_Word number2;
  Dwarf_Word offset;
} Dwarf_Op;


typedef struct
{
  Dwarf_Off CIE_id;

  const uint8_t *initial_instructions;
  const uint8_t *initial_instructions_end;

  Dwarf_Word code_alignment_factor;
  Dwarf_Sword data_alignment_factor;
  Dwarf_Word return_address_register;

  const char *augmentation;

  const uint8_t *augmentation_data;
  size_t augmentation_data_size;
  size_t fde_augmentation_data_size;
} Dwarf_CIE;

typedef struct
{
  Dwarf_Off CIE_pointer;

  const uint8_t *start;
  const uint8_t *end;
} Dwarf_FDE;

typedef union
{
  Dwarf_Off CIE_id;
  Dwarf_CIE cie;
  Dwarf_FDE fde;
} Dwarf_CFI_Entry;

// TODO consider
// #define LIBDW_CIE_ID 0xffffffffffffffffULL
// #define dwarf_cfi_cie_p(entry)	((entry)->cie.CIE_id == LIBDW_CIE_ID)

typedef struct Dwarf_Frame_s Dwarf_Frame;

typedef struct Dwarf_CFI_s Dwarf_CFI;

typedef struct Dwarf Dwarf;

extern Dwarf *dwarf_begin (int fildes, Dwarf_Cmd cmd);

extern int dwarf_end (Dwarf *dwarf);

extern int dwarf_next_lines (Dwarf *dwarf, Dwarf_Off off,
			     Dwarf_Off *next_off, Dwarf_CU **cu,
			     Dwarf_Files **srcfiles, size_t *nfiles,
			     Dwarf_Lines **srclines, size_t *nlines);

extern Dwarf_Line *dwarf_onesrcline (Dwarf_Lines *lines, size_t idx);

extern const char *dwarf_linesrc (Dwarf_Line *line,
				  Dwarf_Word *mtime, Dwarf_Word *length);

extern int dwarf_linebeginstatement (Dwarf_Line *line, bool *flagp);
]]

M.create_map = function(binary)
    local binaryMap = {}
    local sourceMaps = {}


    
    return {
        sourceMaps = sourceMaps,
        binaryMap = binaryMap,
    }
    -- read the binary with libdw, read all the lines, 
    -- read the binar
end

-- C:
--[[

    assert(dwarf);

    Dwarf_Off offset;
    Dwarf_Lines* srcLines;
    size_t nfiles;
    size_t nlines;
    Dwarf_CU* cu;

    while (true) {
        int result = dwarf_next_lines (dwarf, offset,
                         &offset, &cu,
                         NULL, &nfiles,
                         &srcLines, &nlines);
        assert(result == 0 || result == 1);
        if (result == 1) {
            break;
        }

        printf("got %zu lines\n", nlines);
        for (size_t i = 0; i < nlines; i++) {
            Dwarf_Line* line = dwarf_onesrcline(srcLines, i);
            Dwarf_Word mtime;
            Dwarf_Word length;
            const char* name = dwarf_linesrc(line, &mtime, &length);
            // printf("%.128s\n", name);
            bool isStatement;
            assert(dwarf_linebeginstatement(line, &isStatement) == 0);
            if (isStatement) {
                int lineNumber;
                assert(dwarf_lineno(line, &lineNumber) == 0);
                printf("got statement for line number %i", lineNumber);
            }
        }

    }
--]]

M.debug = function()
    local uv = require("luv")
    local libdw = ffi.load("dw")
    local fd = uv.fs_open("/home/daniel/libdwtest/a.out", "r", 0) -- TODO consider mode
    local dwarf = libdw.dwarf_begin(fd, libdw.DWARF_C_READ)
    
    local offset = ffi.new("Dwarf_Off")

    while true do
    end


    libdw.dwarf_end(dwarf)
    print("hello")
end

return M
