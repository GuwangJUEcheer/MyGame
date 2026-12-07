package com.mxw.uifl.controls.ninja3v3
{
   import com.mxw.common.API;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class Ninja3v3ChallengeDeclarationWindow extends UIWindow
   {
      
      private var _targetPartyId:int;
      
      private var _targetName:TextField;
      
      private var _input:MTextInput2;
      
      public function Ninja3v3ChallengeDeclarationWindow()
      {
         super(470,235,true);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = "发起普通切磋";
         addChild(label("挑战目标",12,11111288,false,_contentBg.x + 35,_contentBg.y + 23,80));
         _targetName = label("",15,16757575,true,_contentBg.x + 112,_contentBg.y + 20,310);
         addChild(_targetName);
         addChild(label("挑战宣言",12,15258820,true,_contentBg.x + 35,_contentBg.y + 67,80));
         _input = new MTextInput2();
         _input.enableInput = true;
         _input.maxChars = 40;
         _input.align = "left";
         _input.setSize(310,25);
         _input.x = _contentBg.x + 112;
         _input.y = _contentBg.y + 64;
         addChild(_input);
         addChild(label("请输入1至40个字符，宣言会展示给对方队长。",12,10066329,false,_contentBg.x + 70,_contentBg.y + 101,330,"center"));
         addChild(label("切磋不会累计赛季积分、胜场、场次，也不会发放比赛奖励。",12,16750848,true,_contentBg.x + 35,_contentBg.y + 128,400,"center"));
         var confirm:MButton3 = BaseUtil.getButton("发送切磋");
         confirm.width = 105;
         confirm.x = 124;
         confirm.y = 207;
         confirm.addEventListener(MouseEvent.CLICK,onConfirm,false,0,true);
         addChild(confirm);
         var cancel:MButton3 = BaseUtil.getButton("取消");
         cancel.width = 90;
         cancel.x = 256;
         cancel.y = 207;
         cancel.addEventListener(MouseEvent.CLICK,onCancel,false,0,true);
         addChild(cancel);
      }
      
      public function setData(param1:int, param2:String) : void
      {
         _targetPartyId = param1;
         _targetName.text = param2 != "" ? "【" + param2 + "】" : "目标小队";
      }
      
      private function onConfirm(param1:MouseEvent) : void
      {
         var declaration:String = _input && _input.text ? _input.text.replace(/^\s+|\s+$/g,"") : "";
         if(declaration.length < 1 || declaration.length > 40)
         {
            API.ui.addNotice("挑战宣言需要1至40个字符");
            return;
         }
         var targetPartyId:int = _targetPartyId;
         closeSelf();
         API.client.requestNinja3v3Challenge(targetPartyId,declaration);
      }
      
      private function onCancel(param1:MouseEvent) : void
      {
         closeSelf();
      }
      
      private function closeSelf() : void
      {
         PopUpMananger.removeWindow(this);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         closeSelf();
      }
      
      private function label(param1:String, param2:int, param3:uint, param4:Boolean, param5:Number, param6:Number, param7:Number, param8:String = "left") : TextField
      {
         var result:TextField = new TextField();
         result.x = param5;
         result.y = param6;
         result.width = param7;
         result.height = 24;
         result.mouseEnabled = false;
         result.selectable = false;
         result.defaultTextFormat = new TextFormat("_sans",param2,param3,param4,null,null,null,null,param8);
         result.text = param1;
         return result;
      }
   }
}

