package com.mxw.uifl.biguan
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class ShouyiWindow extends Sprite
   {
      
      private var _zqGain:int;
      
      private var experienceBg:Sprite;
      
      private var zhenQi:MLabel;
      
      private var dangQianShouyiTf:MLabel;
      
      private var lingquBtn:MButton3;
      
      private var experience:MLabel;
      
      private var gongLue1_Btn:MButton3;
      
      private var zhenQiBg:Sprite;
      
      private var background:Sprite;
      
      private var zhenQiLable:MLabel;
      
      private var experienceLable:MLabel;
      
      private var _expGain:int;
      
      public function ShouyiWindow()
      {
         super();
         this.init();
      }
      
      private function setMLabel(param1:MLabel, param2:int, param3:int, param4:int, param5:int = 18) : void
      {
         param1.adjustContent = false;
         param1.x = param2;
         param1.y = param3;
         param1.width = param4;
         param1.height = param5;
         addChild(param1);
      }
      
      private function init() : void
      {
         this.background = new MPane_background();
         this.background.x = 0;
         this.background.y = 0;
         this.background.width = 245;
         this.background.height = 110;
         addChild(this.background);
         this.experienceBg = new MTextInput_background();
         this.experienceBg.x = 91;
         this.experienceBg.y = 41;
         this.experienceBg.width = 82;
         this.experienceBg.height = 21;
         addChild(this.experienceBg);
         this.zhenQiBg = new MTextInput_background();
         this.zhenQiBg.x = 91;
         this.zhenQiBg.y = 69;
         this.zhenQiBg.width = 82;
         this.zhenQiBg.height = 21;
         addChild(this.zhenQiBg);
         this.dangQianShouyiTf = BaseUtil.getLabel(CN.BIGUAN_DANGQIAN_SHOUYI,16777215,true);
         this.setMLabel(this.dangQianShouyiTf,4,10,146,18);
         this.experienceLable = BaseUtil.getLabel(CN.SHOUYI_EXPERIENCE,16777215,true);
         this.setMLabel(this.experienceLable,6,40,72,18);
         this.experience = BaseUtil.getLabel("",16777215);
         this.setMLabel(this.experience,93,40,77,18);
         this.zhenQiLable = BaseUtil.getLabel(CN.SHOUYI_ZHENQI,16777215,true);
         this.setMLabel(this.zhenQiLable,6,70,85,18);
         this.zhenQi = BaseUtil.getLabel("",16777215);
         this.setMLabel(this.zhenQi,93,68,77,18);
         this.lingquBtn = new MButtonF();
         this.lingquBtn.x = 193;
         this.lingquBtn.y = 49;
         this.lingquBtn.text = CN.AWARD_BTN;
         this.lingquBtn.isScale9Grid = false;
         this.lingquBtn.width = UIConfig.btn_width_two;
         this.lingquBtn.addEventListener(MouseEvent.CLICK,this.onClickLingqu,false,0,true);
         addChild(this.lingquBtn);
         this.lingquBtn.visible = false;
         this.gongLue1_Btn = new MButtonF();
         this.gongLue1_Btn.x = 193;
         this.gongLue1_Btn.y = 72;
         this.gongLue1_Btn.text = CN.GATEINFO_GONGLUE;
         this.gongLue1_Btn.isScale9Grid = false;
         this.gongLue1_Btn.width = UIConfig.btn_width_two;
         this.gongLue1_Btn.isDelay = true;
         this.gongLue1_Btn.visible = false;
         this.gongLue1_Btn.addEventListener(MouseEvent.CLICK,this.onClickGonglue,false,0,true);
         addChild(this.gongLue1_Btn);
      }
      
      private function onClickGonglue(param1:MouseEvent) : void
      {
         Config.gotoXiuXingSearch();
      }
      
      private function onClickLingqu(param1:MouseEvent) : void
      {
         API.ui.content.showLingquPane();
         if(API.ui.content.lingquShouyi)
         {
            API.ui.content.lingquShouyi.setData(this._expGain,this._zqGain);
         }
      }
      
      public function setData(param1:int, param2:int) : void
      {
         this._expGain = param1;
         this._zqGain = param2;
         this.experience.text = "" + param1;
         this.zhenQi.text = "" + param2;
         this.onClickLingqu(null);
      }
   }
}

