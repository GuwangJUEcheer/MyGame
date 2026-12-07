package com.mxw.uifl.controls.char
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.mai.MaiStatistic;
   import com.mxw.uifl.base.controls.MTabButton;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.controls.jingMai.JingMaiPanel;
   
   public class CharOtherJinmaiWindow extends UIWindow
   {
      
      private var jingMaiPanel:JingMaiPanel;
      
      public var tabBtn1:MTabButton;
      
      public function CharOtherJinmaiWindow()
      {
         super(447,444,false);
      }
      
      private function dolayout() : void
      {
         this.tabBtn1.x = _contentBg.x + 10;
         this.tabBtn1.y = _contentBg.y + UIConfig.BORDER_GAP;
         this.jingMaiPanel.x = _contentBg.x + UIConfig.BORDER_GAP;
         this.jingMaiPanel.y = this.tabBtn1.y + this.tabBtn1.height - 2;
         this.tabBtn1.selected = true;
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = LangUtil.get("JIEHUN_TA_BAMEN");
         _contentBg = new MYellow_background();
         _contentBg.x = UIConfig.CONTENT_GAP;
         _contentBg.y = 38;
         _contentBg.width = background.width - UIConfig.CONTENT_GAP * 2;
         _contentBg.height = _height - 46;
         addChild(_contentBg);
         this.tabBtn1 = new MTabButtonF();
         this.tabBtn1.text = CN.CHAR_TAB_BTN[1];
         this.jingMaiPanel = new JingMaiPanel(false);
         addChild(this.jingMaiPanel);
         addChild(this.tabBtn1);
         this.dolayout();
      }
      
      public function setData(param1:Object) : void
      {
         this.jingMaiPanel.maiData = param1 as MaiStatistic;
      }
   }
}

