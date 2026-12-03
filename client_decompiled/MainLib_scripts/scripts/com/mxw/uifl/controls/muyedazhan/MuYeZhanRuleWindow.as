package com.mxw.uifl.controls.muyedazhan
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.controls.component.LeafBorder;
   
   public class MuYeZhanRuleWindow extends MWindow
   {
      
      private var _textArea:TextArea2;
      
      private var _contentBg:LeafBorder;
      
      public function MuYeZhanRuleWindow()
      {
         super();
         this.createChildren();
      }
      
      override public function get width() : Number
      {
         return background.width;
      }
      
      override public function get height() : Number
      {
         return background.height;
      }
      
      private function createChildren() : void
      {
         background = new MessageTipPane2_background();
         background.width = 527;
         background.height = 300;
         addChild(background);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         this._contentBg = new LeafBorder(30);
         this._contentBg.setSize(background.width - UIConfig.CONTENT_GAP * 2,background.height - UIConfig.CONTENT_GAP - 32);
         this._contentBg.setPosition(UIConfig.CONTENT_GAP,32);
         this._contentBg.labelText = LangUtil.get("MUYEBATTLE_RULE");
         addChild(this._contentBg);
         this._textArea = new TextArea2();
         this._textArea.hasGlow = true;
         this._textArea.setSize(this._contentBg.width,this._contentBg.height - 10);
         this._textArea.setPosition(this._contentBg.x,this._contentBg.y + 10);
         addChild(this._textArea);
         var _loc1_:Object = ImgUtil.getImg(ImgType.MuyeBattle,"notice");
         if(_loc1_ && _loc1_["0"])
         {
            this._textArea.htmlText = _loc1_["0"];
         }
         else
         {
            this._textArea.htmlText = this.getDefaultRuleHtml();
         }
         drawWindowLayout();
      }
      
      private function getDefaultRuleHtml() : String
      {
         return "<font color=\'#ff9100\'>" + "<font color=\'#ffd200\'>一、基本信息</font>\r" + "开启时间：<font color=\'#1e90ff\'>每周二、四、六 19:30-20:00</font>（共 30 分钟）\r" + "参与条件：等级≥<font color=\'#1e90ff\'>30 级</font>，必须在<font color=\'#1e90ff\'>3 线</font>进入\r" + "入　　口：活动开始后，点击主界面<font color=\'#1e90ff\'>「木叶大战」</font>按钮\r" + "组队模式：随机分红队、蓝队，分配后不可更改\r" + "\r" + "<font color=\'#ffd200\'>二、战场规则</font>\r" + "<font color=\'#ffffff\'>1.复活区（安全区）</font>\r" + "出生／复活点为安全区，不可攻击、也不会被攻击\r" + "离开安全区即进入战斗状态\r" + "\r" + "<font color=\'#ffffff\'>2.战斗限制</font>\r" + "同队不能互攻，只能击杀敌队\r" + "战场内禁止使用生命／查克拉灵药\r" + "击杀无罪恶值惩罚\r" + "\r" + "<font color=\'#ffffff\'>3.死亡与复活</font>\r" + "死亡可选择：<font color=\'#1e90ff\'>千纸鹤复活</font>（原地） 或 <font color=\'#1e90ff\'>复活点复活</font>\r" + "未操作则<font color=\'#1e90ff\'>60 秒</font>后自动在复活点复活" + "</font>";
      }
   }
}

