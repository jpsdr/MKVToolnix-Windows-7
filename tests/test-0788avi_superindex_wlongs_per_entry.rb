#!/usr/bin/ruby -w

# T_788avi_superindex_wlongs_per_entry
describe "mkvmerge / AVI reader: reject indx chunk with wLongsPerEntry != 4"

test "mkvmerge --identify rejects an AVI whose indx chunk claims wLongsPerEntry=1" do
  chunk = lambda do |tag, data|
    tag.b + [data.bytesize].pack("V") + data + (data.bytesize.odd? ? "\x00" : "")
  end

  # AVISTREAMHEADER (56 bytes) for a video stream: scale=1, rate=25, length=1
  strh_data = "vids".b
  strh_data << "FMP4"                                  # fccHandler
  strh_data << [0].pack("V")                           # dwFlags
  strh_data << [0].pack("v") << [0].pack("v")          # wPriority, wLanguage
  strh_data << [0].pack("V")                           # dwInitialFrames
  strh_data << [1].pack("V")                           # dwScale
  strh_data << [25].pack("V")                          # dwRate
  strh_data << [0].pack("V")                           # dwStart
  strh_data << [1].pack("V")                           # dwLength
  strh_data << ("\x00" * 20)                           # remaining fields up to 56 bytes

  # BITMAPINFOHEADER (40 bytes): 320x240, compression "FMP4"
  strf_data = [40, 320, 240].pack("V3") + [1, 24].pack("v2") + "FMP4" + ("\x00" * 20)

  # ODML superindex (indx chunk) claiming 1 long per entry and 200000 entries.
  # Valid files must use 4 longs per entry (avisuperindex_entry is 16 bytes);
  # with 1 the parser used to under-allocate aIndex by 4x and then overflow it.
  entries   = [0x4141414141414141, 0x42424242, 1].pack("Q<VV") * 200_000
  indx_data = [1].pack("v") + "\x00\x00" + [200_000].pack("V") + "00dc" + ("\x00" * 12) + entries

  strl_data = chunk.call("LIST", "strl" + chunk.call("strh", strh_data) + chunk.call("strf", strf_data) + chunk.call("indx", indx_data))
  hdrl_data = chunk.call("LIST", "hdrl" + strl_data)
  movi_data = chunk.call("LIST", "movi")
  avi_data  = "RIFF".b + [0].pack("V") + "AVI ".b + hdrl_data + movi_data
  avi_data[4, 4] = [avi_data.bytesize - 8].pack("V")

  IO.write(tmp, avi_data, mode: "wb")

  sys "../src/mkvmerge --identify #{tmp}", :exit_code => :error

  "OK"
end
