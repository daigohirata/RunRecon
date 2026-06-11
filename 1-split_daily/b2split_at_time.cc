#include <TFile.h>
#include <TTree.h>
#include <TSystem.h>

#include <ctime>
#include <iostream>
#include <regex>
#include <string>

// ==============================
// 日付パース（JST）
// ==============================
time_t parse_datetime(const std::string& datetime) {
  struct tm t = {};
  if (!strptime(datetime.c_str(), "%Y-%m-%d_%H-%M-%S", &t)) {
    throw std::runtime_error("Invalid datetime format");
  }
  return mktime(&t);  // JST
}

// ==============================
// YYYY-MM-DD_HH-MM-SS を分解
// ==============================
bool parse_datetime_parts(const std::string& datetime,
                          std::string& date_part,
                          std::string& time_part) {
  std::regex re(R"(^(\d{4}-\d{2}-\d{2})_(\d{2}-\d{2}-\d{2})$)");
  std::smatch match;

  if (std::regex_match(datetime, match, re)) {
    date_part = match[1];
    time_part = match[2];
    return true;
  }
  return false;
}

// ==============================
// 入力ファイル名から prefix と日付抽出
// ==============================
bool parse_input_filename(const std::string& filepath,
                          std::string& prefix,
                          std::string& date_part) {
  std::string filename =
      filepath.substr(filepath.find_last_of("/\\") + 1);

  std::regex re(R"(^(.+?)(\d{4}-\d{2}-\d{2})_00-00-00\.root$)");
  std::smatch match;

  if (std::regex_match(filename, match, re)) {
    prefix = match[1];
    date_part = match[2];
    return true;
  }
  return false;
}

// ==============================
// main
// ==============================
int main(int argc, char** argv) {
  if (argc < 4) {
    std::cout << "Usage: ./b2split_at_time <file> <YYYY-MM-DD_HH-MM-SS> <output_dir>\n";
    return 1;
  }

  std::string filepath = argv[1];
  std::string date_str = argv[2];
  std::string output_dir = argv[3];

  // --- datetime検証 ---
  std::string date_part_input, time_part;
  if (!parse_datetime_parts(date_str, date_part_input, time_part)) {
    std::cerr << "Error: invalid datetime format\n";
    return 1;
  }

  time_t target_time;
  try {
    target_time = parse_datetime(date_str);
  } catch (...) {
    std::cerr << "Error: failed to parse datetime\n";
    return 1;
  }

  // --- 入力ファイル解析 ---
  std::string prefix, date_part_file;
  if (!parse_input_filename(filepath, prefix, date_part_file)) {
    std::cerr << "Error: invalid input filename format\n";
    return 1;
  }

  // 日付一致チェック（事故防止）
  if (date_part_input != date_part_file) {
    std::cerr << "Error: date mismatch between input file and argument\n";
    return 1;
  }

  // --- 出力ファイル ---
  std::string out_before =
      output_dir + "/" + prefix + date_part_file + "_00-00-00.root";

  std::string out_after =
      output_dir + "/" + prefix + date_part_file + "_" + time_part + ".root";

  std::cout << "Output before: " << out_before << std::endl;
  std::cout << "Output after : " << out_after << std::endl;

  // ==============================
  // ROOT処理
  // ==============================

  TFile* fin = TFile::Open(filepath.c_str());
  if (!fin || fin->IsZombie()) {
    std::cerr << "Error: cannot open input file\n";
    return 1;
  }

  TTree* tree = (TTree*)fin->Get("tree");
  if (!tree) {
    std::cerr << "Error: tree not found\n";
    return 1;
  }

  // --- 出力ファイル先に作る（重要） ---
  TFile* fout_before = new TFile(out_before.c_str(), "RECREATE");
  TTree* tree_before = tree->CloneTree(0);

  TFile* fout_after = new TFile(out_after.c_str(), "RECREATE");
  TTree* tree_after = tree->CloneTree(0);

  // --- branch設定 ---
  double timestamp;
  tree->SetBranchAddress("beam_summary_.timestamp_", &timestamp);

  Long64_t nentries = tree->GetEntries();

  // ==============================
  // メインループ
  // ==============================
  bool switched = false;
  std::cout << "[INFO] Writing to " << out_before << std::endl;
  for (Long64_t i = 0; i < nentries; i++) {
    if (i%10000 == 0) {
      std::cout << "[INFO] Writing " << i << " entry ..." << std::endl;
    }
    tree->GetEntry(i);

    if (timestamp < target_time) {
      fout_before->cd();
      tree_before->Fill();
    } else {
      if (!switched) {
        std::cout << "[INFO] File switched to " << out_after << std::endl;
        std::cout << "[INFO] Writing " << i << " entry ..." << std::endl;
        switched = true;
      }
      fout_after->cd();
      tree_after->Fill();
    }

  }

  // --- 書き込み ---
  fout_before->cd();
  tree_before->Write();
  
  fout_after->cd();
  tree_after->Write();
  
  fin->Close();
  
  std::cout << "Done. \n";
  std::cout << "  before: " << tree_before->GetEntries() << " entries." << "\n";
  std::cout << "  after : " << tree_after->GetEntries()  << " entries." << "\n";
  
  fout_after->Close();
  fout_before->Close();

  return 0;
}