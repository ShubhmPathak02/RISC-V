import os
import re

def analyze_verilog_files():
    dir_path = "."
    verilog_files = [f for f in os.listdir(dir_path) if f.endswith(".v")]
    
    module_ports = {}
    instantiations = []
    
    # Simple regex to find module definitions and their ports
    # e.g., module reg_file ( ... );
    module_def_re = re.compile(
        r"module\s+(\w+)\s*\((.*?)\);", re.DOTALL
    )
    # Simple regex to find instantiations
    # e.g., alu arithmetic_logic_unit ( ... );
    # Avoid matching module definitions by ignoring matches that start with "module"
    inst_re = re.compile(
        r"(?<!module\s)(?<!\w)(\w+)\s+(\w+)\s*\((.*?)\);", re.DOTALL
    )
    
    for filename in verilog_files:
        filepath = os.path.join(dir_path, filename)
        with open(filepath, "r") as f:
            content = f.read()
            
        # Strip comments
        content_no_comments = re.sub(r"//.*", "", content)
        content_no_comments = re.sub(r"/\*.*?\*/", "", content_no_comments, flags=re.DOTALL)
        
        # Find module definitions
        for match in module_def_re.finditer(content_no_comments):
            mod_name = match.group(1)
            ports_block = match.group(2)
            # Find port names
            ports = []
            for port_match in re.finditer(r"(?:input|output)\s+(?:wire|reg)?\s*(?:\[.*?\])?\s*(\w+)", ports_block):
                ports.append(port_match.group(1))
            module_ports[mod_name] = ports
            print(f"Found module definition: {mod_name} with ports: {ports}")
            
        # Find instantiations
        for match in inst_re.finditer(content_no_comments):
            inst_type = match.group(1)
            inst_name = match.group(2)
            conn_block = match.group(3)
            
            # Skip common keywords
            if inst_type in ["reg", "wire", "always", "assign", "initial", "module", "begin", "case", "default", "endcase", "end"]:
                continue
                
            connections = []
            for conn_match in re.finditer(r"\.(\w+)\s*\((.*?)\)", conn_block):
                connections.append(conn_match.group(1))
            instantiations.append({
                "type": inst_type,
                "name": inst_name,
                "connections": connections,
                "file": filename
            })
            print(f"Found instantiation in {filename}: {inst_type} {inst_name} with connected ports: {connections}")

    print("\n--- Verifying Instantiation Ports ---")
    errors = 0
    for inst in instantiations:
        t = inst["type"]
        if t in module_ports:
            defined_ports = set(module_ports[t])
            connected_ports = set(inst["connections"])
            
           
            invalid_ports = connected_ports - defined_ports
            if invalid_ports:
                print(f"ERROR in {inst['file']}: Instantiation '{inst['name']}' of module '{t}' connects to non-existent ports: {invalid_ports}")
                errors += 1
                
            
            missing_ports = defined_ports - connected_ports
            if missing_ports:
                print(f"WARNING in {inst['file']}: Instantiation '{inst['name']}' of module '{t}' does not connect defined ports: {missing_ports}")
        else:
            # Maybe primitive or external module, ignore
            pass

    if errors == 0:
        print("SUCCESS: All internal module port connections verified! No mismatch found.")
    else:
        print(f"FAILED: Found {errors} port connection error(s).")

if __name__ == "__main__":
    analyze_verilog_files()
