// ============================================================================
// File       : alu_env.sv
// Description: UVM Environment — wires together agent, scoreboard, coverage
//
//              KEY INTERVIEW CONCEPT: The environment is the top-level
//              verification container. It instantiates all components and
//              connects them via TLM analysis ports.
//
//              Data flow: DUT → Monitor → Analysis Port → Scoreboard
//                                                      → Coverage
// ============================================================================

class alu_env extends uvm_env;
    `uvm_component_utils(alu_env)

    alu_agent      agent;
    alu_scoreboard sb;
    alu_coverage   cov;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent = alu_agent::type_id::create("agent", this);
        sb    = alu_scoreboard::type_id::create("sb", this);
        cov   = alu_coverage::type_id::create("cov", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        // Monitor broadcasts to both scoreboard and coverage
        agent.mon.ap.connect(sb.ap);
        agent.mon.ap.connect(cov.analysis_export);
    endfunction

endclass
