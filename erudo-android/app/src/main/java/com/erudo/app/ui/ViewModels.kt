package com.erudo.app.ui

import androidx.compose.runtime.Composable
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import androidx.compose.ui.platform.LocalContext
import com.erudo.app.ErudoApplication
import com.erudo.app.di.AppContainer

@Composable
inline fun <reified VM : ViewModel> appViewModel(
    crossinline factory: (AppContainer) -> VM,
): VM {
    val app = LocalContext.current.applicationContext as ErudoApplication
    return viewModel<VM>(
        factory = viewModelFactory {
            initializer { factory(app.container) }
        }
    )
}
