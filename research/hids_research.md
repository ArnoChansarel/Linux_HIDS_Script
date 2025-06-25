# **What is HIDS (Host Intrusion Detection System)**

A Host-Based Intrusion Detection System, or HIDS, is a type of cybersecurity solution that monitors IT systems for signs of suspicious activity to detect unusual behaviors or patterns associated either with human users or applications that could be a sign of a security breach or attempted attack.

HIDS systems are so-named because they operate on individual host systems. In this context, a host could be a server, a PC, or any other type of device that produces logs, metrics, and other data that can be monitored for security purposes.

# **HIDS vs. NIDS (Simplified Explanation)**

Host-Based Intrusion Detection Systems (HIDS) are somewhat similar to Network Intrusion Detection Systems (NIDS), but they work differently.

A **NIDS** watches the network for strange or suspicious behavior by looking at things like logs from network switches. It checks this network data to spot possible threats.

A **HIDS** might also check network activity, but it does this from the point of view of a single computer (called a "host"), not from network devices like switches. Also, a HIDS uses many different types of data — not just network traffic — to detect security problems.

NIDS would be around the HIDS to prevent threats via network, but HIDS can have their own NIDS inside their code.

![image](https://github.com/user-attachments/assets/19bdd797-3ec1-4394-91ad-e9094b05c355)


# **How Does Host-Based Intrusion Detection Work?**

Host-Based Intrusion Detection (HIDS) works by checking data from a computer or server to find anything strange or suspicious.

It looks at things like login records, system messages, and app activity. Even if the data isn’t about security, weird patterns can still show something is wrong.

For example, if a HIDS sees that an app is suddenly getting lots of requests from unknown IP addresses, it might mean someone is trying to break in. Security teams can then block those IPs.

To be more accurate, a HIDS puts together different types of data — like network activity and app logs — to understand if there’s a real problem.

# **Types of HIDS**

There are two main types of Host-Based Intrusion Detection Systems:

* **Agent-based HIDS:** This type uses a small program (called an agent) installed on each computer to collect data. It works well but uses more system resources.

* **Agentless HIDS:** This type collects data without installing anything on the computer. It’s harder to set up and may not get as much information, but it uses fewer resources.

# **What Can a HIDS Do?**

When a HIDS finds a possible security problem, it can do three main things:

* **Alerting:** It sends a warning to the IT or security team. Good HIDS tools can also show how serious the problem is, so teams know which alerts need quick attention and which don’t.

* **Reporting:** It creates reports that show what kinds of security problems have happened, how often, and where. This helps teams understand long-term trends and the overall security status.

* **Response:** Some HIDS tools can act automatically. For example, if it sees someone trying to break in, it can block that person by updating firewall rules. This helps fix problems faster without needing someone to do it manually.

# How can I make my **HIDS** secure ? Encryption..?
In this case I have chosen the SHA256sum to do research on.

Encryption Hashing:
Imagine a magic machine where you put your favourite fruit in and gives you a secret code that looks like abc123...

You put in the same fruit tomorrow — you get exactly the same code...

But if the fruit changes even a little bit (a bite is missing) — the code is totally different.

That’s what SHA256 does with files or messages.
- Encrypting your files is the best way to go. The HIDS is able to encrypt and check the integrity of your files.
- There are multiple methods of encryption.





# What is the baseline? How to get the baseline idea started ?
  
It's the “original snapshot” or “reference picture”(screenshot) of the files you want to protect.

 - When you run the script for the first time (init), it looks at all important files and creates a list of their fingerprints (called hashes).
 - These fingerprints are saved in a file called the baseline file (/var/lib/hids_baseline.sha256).
 - Later, when you run the script again (check), it compares the current fingerprints with the baseline.
 - If anything changed (file modified, deleted, or new files), the fingerprints will be different, and the script will alert you.
 - Automated or not ?

   
Think of it like this:

  - You take a photo of a tidy room (the baseline).
  - Later, you look again and see if anything moved or got broken.
  - If something is different, you know something changed.
  - Run it as routine at the same time everyday.

# Conclusion: The role of HIDS in modern security architecture

As part of a broader security strategy, a HIDS is a valuable tool for helping to detect risks that affect servers, PCs, or other hosts/devices. Using the insights through a well-configured HIDS, teams can get ahead of security threats before hosts are compromised.
Combine it with newtork, task load/performance and logging tools/assets and they like the Avengers, Very hard to beat.
