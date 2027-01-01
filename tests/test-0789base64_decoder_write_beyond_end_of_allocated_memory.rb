#!/usr/bin/ruby -w

# T_789base64_decoder_write_beyond_end_of_allocated_memory
describe "mkvmerge / Base64 decoder: potentially writing up to two bytes beyond the end of the heap-allocated memory buffer"

src = "data/mkv/mkvtoolnix-base64-poc-bhaveshyt.infinity@gmail.com.ogg"
test_identify src
test_merge src
