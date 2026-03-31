// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract Population {
    uint dnaModulus = 10 ** 16;
    uint public populationCount;
    uint public coupleCount;

    enum Genders { male, female }

    struct Human {
        string name;
        uint dna;
        Genders gender;
        bool isMarried;
    }

    struct Couple {
        address husband;
        address wife;
    }

    mapping(address => Human) public humans;
    mapping(uint => Couple) internal couples;
    mapping(address => uint[]) public HumanSons;
    mapping(address => address) public spouseOf;

    event NewBorn(string name, address babyAddress, uint dna);
    event CoupleMarried(address husband, address wife);

    error NotMarried(address _person);

    constructor(address _mother) {
        // Adam
        humans[msg.sender] = Human("Adam", uint(keccak256(abi.encodePacked("Adam"))) % dnaModulus, Genders.male, true);
        // Hawa
        humans[_mother] = Human("Hawa", uint(keccak256(abi.encodePacked("Hawa"))) % dnaModulus, Genders.female, true);
        
        couples[0] = Couple(msg.sender, _mother);
        spouseOf[msg.sender] = _mother;
        spouseOf[_mother] = msg.sender;
        
        populationCount = 2;
        coupleCount = 1;
    }

    function generateDna(uint fatherDna, uint motherDna) internal view returns(uint) {
        return uint(keccak256(abi.encodePacked(fatherDna, motherDna, block.timestamp))) % dnaModulus;
    }
}

contract HumanContract is Population {
    constructor(address _mother) Population(_mother) {}

    function getHumanDetails(address _address) public view returns(string memory, bool, Genders, string memory) {
        Human storage person = humans[_address];
        require(bytes(person.name).length != 0, "Human exists not");
        if (person.isMarried) {
            address spouseAddr = spouseOf[_address];
            return (person.name, true, person.gender, humans[spouseAddr].name);
        }
        return (person.name, false, person.gender, "None");
    }

    function newBorn(string memory name, address motherAddress, Genders _gender) public {
        require(bytes(humans[motherAddress].name).length != 0, "Mother not found");   
        address fatherAddress = spouseOf[motherAddress];
        if (fatherAddress == address(0)) revert NotMarried(motherAddress);
        uint babyDna = generateDna(humans[fatherAddress].dna, humans[motherAddress].dna);
        humans[msg.sender] = Human(name, babyDna, _gender, false);
        populationCount++;
        HumanSons[fatherAddress].push(babyDna); 
        
        emit NewBorn(name, msg.sender, babyDna);
    }

    function coupleMarried(address _wife) public {
        address _husband = msg.sender;
        require(bytes(humans[_husband].name).length != 0 && bytes(humans[_wife].name).length != 0, "Both must exist");
        require(!humans[_husband].isMarried && !humans[_wife].isMarried, "Already married");
        require(humans[_husband].gender != humans[_wife].gender, "Must be opposite genders");
        humans[_husband].isMarried = true;
        humans[_wife].isMarried = true;
        couples[coupleCount] = Couple(_husband, _wife);
        spouseOf[_husband] = _wife;
        spouseOf[_wife] = _husband;
        coupleCount++;
        emit CoupleMarried(_husband, _wife);
    }
}