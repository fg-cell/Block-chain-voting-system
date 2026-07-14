// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract Voting is Ownable {
    struct Proposal {
        string description;
        uint256 startBlock;
        uint256 endBlock;
        uint256 forVotes;
        uint256 againstVotes;
        bool executed;
        address proposer;
    }

    mapping(uint256 => Proposal) public proposals;
    uint256 public proposalCount;

    // Token contract used for voting power
    IERC20 public token;

    // Mapping to track if an address has voted on a proposal
    mapping(uint256 => mapping(address => bool)) public hasVoted;

    // Events
    event ProposalCreated(uint256 indexed proposalId, address proposer, string description);
    event Voted(uint256 indexed proposalId, address voter, uint8 support, uint256 weight);
    event ProposalExecuted(uint256 indexed proposalId);

    /**
     * @param _token Address of the ERC20 token used for voting
     */
    constructor(address _token) {
        token = IERC20(_token);
    }

    /**
     * Create a new proposal
     * @param description Description of the proposal
     * @param startBlock Start block for voting
     * @param endBlock End block for voting
     */
    function createProposal(string calldata description, uint256 startBlock, uint256 endBlock) public onlyOwner {
        require(startBlock > block.number, "Start block must be in future");
        require(endBlock > startBlock, "End block must be after start block");

        uint256 proposalId = proposalCount++;

        proposals[proposalId] = Proposal({
            description: description,
            startBlock: startBlock,
            endBlock: endBlock,
            forVotes: 0,
            againstVotes: 0,
            executed: false,
            proposer: msg.sender
        });

        emit ProposalCreated(proposalId, msg.sender, description);
    }

    /**
     * Vote on a proposal
     * @param proposalId ID of the proposal to vote on
     * @param support 1 for in favor, 2 against
     */
    function vote(uint256 proposalId, uint8 support) public {
        require(support == 1 || support == 2, "Invalid support value");
        Proposal storage proposal = proposals[proposalId];
        require(block.number >= proposal.startBlock && block.number <= proposal.endBlock, "Voting not active");
        require(!hasVoted[proposalId][msg.sender], "Already voted");

        uint256 weight = token.balanceOf(msg.sender);
        require(weight > 0, "No voting power");

        if (support == 1) {
            proposal.forVotes += weight;
        } else {
            proposal.againstVotes += weight;
        }

        hasVoted[proposalId][msg.sender] = true;

        emit Voted(proposalId, msg.sender, support, weight);
    }

    /**
     * Execute a proposal if it has succeeded
     * @param proposalId ID of the proposal to execute
     */
    function execute(uint256 proposalId) public {
        Proposal storage proposal = proposals[proposalId];
        require(block.number > proposal.endBlock, "Voting not ended");
        require(!proposal.executed, "Already executed");
        require(proposal.forVotes > proposal.againstVotes, "Proposal not passed");

        proposal.executed = true;
        emit ProposalExecuted(proposalId);
    }

    /**
     * Get the current status of a proposal
     * @param proposalId ID of the proposal
     * @return status 0 = ongoing, 1 = succeeded, 2 = failed, 3 = executed
     */
    function proposalState(uint256 proposalId) public view returns (uint8) {
        Proposal storage proposal = proposals[proposalId];
        if (block.number < proposal.startBlock) return 0; // Not started
        if (block.number > proposal.endBlock) {
            if (proposal.executed) return 3; // Executed
            if (proposal.forVotes > proposal.againstVotes) return 1; // Succeeded
            return 2; // Failed
        }
        return 0; // Ongoing
    }

    /**
     * Get the total votes (for + against) for a proposal
     * @param proposalId ID of the proposal
     * @return total votes
     */
    function totalVotes(uint256 proposalId) public view returns (uint256) {
        Proposal storage proposal = proposals[proposalId];
        return proposal.forVotes + proposal.againstVotes;
    }
}