import 'package:flutter/material.dart';
import 'dashboard_content.dart';
import 'riwayat_content.dart';
import 'tunggakan_content.dart';
import 'pengaturan_content.dart';
import 'ekspor_content.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';

enum NavPage { dashboard, riwayat, tunggakan, pengaturan, ekspor }

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  NavPage _currentPage = NavPage.dashboard;
  bool _isSidebarCollapsed = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWeb = screenWidth > 1024;
    final isMobile = screenWidth <= 600;

    if (isMobile) {
      // Mobile layout with bottom navigation
      return Scaffold(
        body: Column(
          children: [
            _buildMobileHeader(),
            Expanded(child: _buildContent()),
          ],
        ),
        bottomNavigationBar: _buildBottomNavigation(),
      );
    }

    // Web/Tablet layout with sidebar
    return Scaffold(
      key: _scaffoldKey,
      body: Row(
        children: [
          if (isWeb) _buildSidebar(),
          Expanded(
            child: Column(
              children: [
                _buildHeader(isWeb),
                Expanded(child: _buildContent()),
              ],
            ),
          ),
        ],
      ),
      drawer: !isWeb ? Drawer(child: _buildSidebar(isDrawer: true)) : null,
    );
  }


  Widget _buildContent() {
    switch (_currentPage) {
      case NavPage.dashboard:
        return const DashboardContent();
      case NavPage.riwayat:
        return const RiwayatContent();
      case NavPage.tunggakan:
        return const TunggakanContent();
      case NavPage.pengaturan:
        return const PengaturanContent();
      case NavPage.ekspor:
        return const EksporContent();
    }
  }

  // Mobile bottom navigation
  Widget _buildBottomNavigation() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.08), offset: Offset(0, -2), blurRadius: 8),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.dashboard_rounded, 'Dashboard', NavPage.dashboard),
              _buildNavItem(Icons.history_rounded, 'Riwayat', NavPage.riwayat),
              _buildNavItem(Icons.payments_rounded, 'Tunggakan', NavPage.tunggakan),
              _buildNavItem(Icons.settings_rounded, 'Pengaturan', NavPage.pengaturan),
              _buildNavItem(Icons.download_rounded, 'Ekspor', NavPage.ekspor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, NavPage page) {
    final isActive = _currentPage == page;
    return InkWell(
      onTap: () => setState(() => _currentPage = page),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF1A227F).withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24,
              color: isActive ? const Color(0xFF1A227F) : Colors.grey,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                color: isActive ? const Color(0xFF1A227F) : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileHeader() {
    String pageTitle = _getPageTitle();
    
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8,
        left: 16,
        right: 16,
        bottom: 12,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF1A227F),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.shield, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pageTitle,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const Text(
                  'Desa Merden',
                  style: TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ],
            ),
          ),
          Stack(
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.notifications_none, color: Colors.white),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getPageTitle() {
    switch (_currentPage) {
      case NavPage.dashboard:
        return 'Kalkulator PBB';
      case NavPage.riwayat:
        return 'Riwayat Input';
      case NavPage.tunggakan:
        return 'Data Tunggakan';
      case NavPage.pengaturan:
        return 'Pengaturan';
      case NavPage.ekspor:
        return 'Ekspor Data';
    }
  }

  Widget _buildSidebar({bool isDrawer = false}) {
    final isCollapsed = _isSidebarCollapsed && !isDrawer;
    final sidebarWidth = isCollapsed ? 72.0 : 260.0;
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: sidebarWidth,
      color: const Color(0xFF1A227F),
      child: Column(
        children: [
          _buildSidebarBrand(isCollapsed),
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(
                horizontal: isCollapsed ? 8 : 12,
                vertical: 24,
              ),
              children: [
                _buildSidebarItem(Icons.dashboard_rounded, 'Dashboard', NavPage.dashboard, isCollapsed),
                _buildSidebarItem(Icons.history_rounded, 'Riwayat Input', NavPage.riwayat, isCollapsed),
                _buildSidebarItem(Icons.payments_rounded, 'Data Tunggakan', NavPage.tunggakan, isCollapsed),
                const Divider(color: Colors.white10, height: 32),
                _buildSidebarItem(Icons.settings_rounded, 'Pengaturan', NavPage.pengaturan, isCollapsed),
                _buildSidebarItem(Icons.download_rounded, 'Ekspor Data', NavPage.ekspor, isCollapsed),
              ],
            ),
          ),
          if (!isCollapsed) _buildSidebarUser(),
          if (isCollapsed) _buildCollapseButton(isCollapsed),
          if (!isCollapsed) 
             Container(
               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
               child: OutlinedButton.icon(
                 onPressed: () {
                   context.read<AuthService>().logout();
                   Navigator.pushReplacementNamed(context, '/');
                 },
                 icon: const Icon(Icons.logout, size: 18),
                 label: const Text('Logout'),
                 style: OutlinedButton.styleFrom(
                   foregroundColor: Colors.white70,
                   side: const BorderSide(color: Colors.white24),
                   padding: const EdgeInsets.symmetric(vertical: 12),
                 ),
               ),
             ),
           if (!isCollapsed) const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildCollapseButton(bool isCollapsed) {
    if (!isCollapsed) return const SizedBox.shrink(); // Hide if expanded, we want logout there instead or handle differently if we want both
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Colors.white10)),
      ),
      child: InkWell(
        onTap: () => setState(() => _isSidebarCollapsed = !_isSidebarCollapsed),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white10,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isCollapsed ? Icons.chevron_right : Icons.chevron_left,
                color: Colors.white70,
                size: 20,
              ),
              if (!isCollapsed) ...[
                const SizedBox(width: 8),
                const Text(
                  'Collapse',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSidebarBrand(bool isCollapsed) {
    return Container(
      padding: EdgeInsets.all(isCollapsed ? 16 : 24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        mainAxisAlignment: isCollapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.shield, color: Colors.white, size: 24),
          ),
          if (!isCollapsed) ...[
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sistem PBB',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  'Desa Merden',
                  style: TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSidebarItem(IconData icon, String label, NavPage page, bool isCollapsed) {
    final isActive = _currentPage == page;
    
    return Tooltip(
      message: isCollapsed ? label : '',
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(
          color: isActive ? Colors.white.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: InkWell(
          onTap: () {
            setState(() => _currentPage = page);
            if (MediaQuery.of(context).size.width <= 1024 && MediaQuery.of(context).size.width > 600) {
              Navigator.pop(context);
            }
          },
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isCollapsed ? 0 : 12,
              vertical: 12,
            ),
            child: Row(
              mainAxisAlignment: isCollapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
              children: [
                Icon(icon, color: isActive ? Colors.white : Colors.white70, size: 22),
                if (!isCollapsed) ...[
                  const SizedBox(width: 12),
                  Text(
                    label,
                    style: TextStyle(
                      color: isActive ? Colors.white : Colors.white70,
                      fontSize: 14,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSidebarUser() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black26,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.white24,
              child: Icon(Icons.person, color: Colors.white, size: 20),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Admin Desa',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'admin@merden.id',
                    style: TextStyle(color: Colors.white54, fontSize: 11),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isWeb) {
    String pageTitle = _getPageTitle();

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: Row(
        children: [
          if (!isWeb)
            IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            ),

          const Text('Aplikasi', style: TextStyle(color: Color(0xFF666985), fontSize: 14)),
          const Icon(Icons.chevron_right, size: 18, color: Color(0xFF666985)),
          Text(
            pageTitle,
            style: const TextStyle(color: Color(0xFF1A227F), fontWeight: FontWeight.w600, fontSize: 14),
          ),
          const Spacer(),
          Stack(
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.notifications_none, color: Color(0xFF666985)),
              ),
              Positioned(
                right: 12,
                top: 12,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
