import UIKit
import SnapKit

class VortexArchiveViewController: UIViewController {
    private let backgroundImage = UIImageView()
    private let resultsTable = UITableView()
    private let exitButton = UIButton(type: .system)
    private let purgeButton = UIButton(type: .system)
    private let headerLabel = UILabel()
    private var archivedResults: [VortexPlayResult] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        buildInterface()
        loadArchivedResults()
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }
    
    private func buildInterface() {
        view.backgroundColor = .black
        
        backgroundImage.image = UIImage(named: "gamebsck")
        backgroundImage.contentMode = .scaleAspectFill
        view.addSubview(backgroundImage)
        backgroundImage.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        let darkOverlay = UIView()
        darkOverlay.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        view.addSubview(darkOverlay)
        darkOverlay.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        headerLabel.text = "Game History"
        headerLabel.font = UIFont.boldSystemFont(ofSize: 32)
        headerLabel.textColor = .white
        headerLabel.textAlignment = .center
        view.addSubview(headerLabel)
        
        exitButton.setTitle("← Back", for: .normal)
        exitButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 18)
        exitButton.setTitleColor(.white, for: .normal)
        exitButton.addTarget(self, action: #selector(handleExit), for: .touchUpInside)
        view.addSubview(exitButton)
        
        purgeButton.setTitle("Clear", for: .normal)
        purgeButton.titleLabel?.font = UIFont.systemFont(ofSize: 16)
        purgeButton.setTitleColor(.white, for: .normal)
        purgeButton.backgroundColor = UIColor(red: 0.8, green: 0.2, blue: 0.2, alpha: 1.0)
        purgeButton.layer.cornerRadius = 8
        purgeButton.addTarget(self, action: #selector(handlePurge), for: .touchUpInside)
        view.addSubview(purgeButton)
        
        resultsTable.backgroundColor = .clear
        resultsTable.separatorStyle = .none
        resultsTable.delegate = self
        resultsTable.dataSource = self
        resultsTable.register(VortexArchiveCell.self, forCellReuseIdentifier: "ArchiveCell")
        view.addSubview(resultsTable)
        
        headerLabel.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        
        exitButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.leading.equalToSuperview().offset(20)
        }
        
        purgeButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.trailing.equalToSuperview().offset(-20)
            make.width.equalTo(80)
            make.height.equalTo(36)
        }
        
        resultsTable.snp.makeConstraints { make in
            make.top.equalTo(headerLabel.snp.bottom).offset(20)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide)
        }
    }
    
    private func loadArchivedResults() {
        archivedResults = VortexArchiveHandler.retrieveArchive().reversed()
        resultsTable.reloadData()
    }
    
    @objc private func handleExit() {
        dismiss(animated: true)
    }
    
    @objc private func handlePurge() {
        let panel = VortexModalPanel()
        panel.setupContent(header: "Clear History?", body: "Are you sure you want to clear all game history?", actions: [
            (title: "Cancel", handler: {}),
            (title: "Clear", handler: { [weak self] in
                VortexArchiveHandler.purgeArchive()
                self?.loadArchivedResults()
            })
        ])
        panel.display(in: view)
    }
}

extension VortexArchiveViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return archivedResults.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ArchiveCell", for: indexPath) as! VortexArchiveCell
        cell.populate(with: archivedResults[indexPath.row])
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 100
    }
}

class VortexArchiveCell: UITableViewCell {
    private let cellContainer = UIView()
    private let styleLabel = UILabel()
    private let pointsLabel = UILabel()
    private let victorLabel = UILabel()
    private let timeLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        configureCell()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func configureCell() {
        backgroundColor = .clear
        selectionStyle = .none
        
        cellContainer.backgroundColor = UIColor(white: 0.2, alpha: 0.7)
        cellContainer.layer.cornerRadius = 12
        contentView.addSubview(cellContainer)
        
        styleLabel.font = UIFont.boldSystemFont(ofSize: 18)
        styleLabel.textColor = .white
        cellContainer.addSubview(styleLabel)
        
        pointsLabel.font = UIFont.systemFont(ofSize: 16)
        pointsLabel.textColor = UIColor(white: 0.9, alpha: 1.0)
        cellContainer.addSubview(pointsLabel)
        
        victorLabel.font = UIFont.boldSystemFont(ofSize: 16)
        victorLabel.textColor = UIColor(red: 0.2, green: 0.8, blue: 0.4, alpha: 1.0)
        cellContainer.addSubview(victorLabel)
        
        timeLabel.font = UIFont.systemFont(ofSize: 12)
        timeLabel.textColor = UIColor(white: 0.7, alpha: 1.0)
        cellContainer.addSubview(timeLabel)
        
        cellContainer.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(8)
        }
        
        styleLabel.snp.makeConstraints { make in
            make.top.leading.equalToSuperview().offset(12)
        }
        
        pointsLabel.snp.makeConstraints { make in
            make.top.equalTo(styleLabel.snp.bottom).offset(8)
            make.leading.equalToSuperview().offset(12)
        }
        
        victorLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(12)
            make.trailing.equalToSuperview().offset(-12)
        }
        
        timeLabel.snp.makeConstraints { make in
            make.bottom.trailing.equalToSuperview().offset(-12)
        }
    }
    
    func populate(with result: VortexPlayResult) {
        styleLabel.text = result.style.rawValue + " Mode"
        pointsLabel.text = "Player: \(result.humanPoints) | Computer: \(result.aiPoints)"
        victorLabel.text = "Winner: \(result.victor)"
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .short
        dateFormatter.timeStyle = .short
        timeLabel.text = dateFormatter.string(from: result.date)
    }
}

